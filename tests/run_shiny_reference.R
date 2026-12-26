#-------------------------------------------------------------------------------
# Reference run of the ORIGINAL Shiny tool, without a browser (shiny::testServer)
#
# Usage:
#   R -f tests/run_shiny_reference.R --args <step> <parameters.csv> <original_app_dir>
#     step             : import | elt | yelt | visualisation
#     parameters.csv   : the SAME parameter file as the headless run
#     original_app_dir : a COPY of the original Shiny code (unmodified)
#
# The server function of the original tool is run with simulated clicks, using
# the input values of the parameter file (UI defaults otherwise). Each step is
# run in a new R process, like a new Shiny session.
#
# YELT with supplementation (run_supplementation = TRUE): the "Supplementation"
# tab is filled from the supplementation_* parameters, then each "Severity
# choice" is taken from the supplementation_distributions file (same file as
# the headless run). A display bug of update_tab_suppp is patched in memory
# (see below).
#
# Warning: the original import step writes its mapping files INTO the exposure
# folder. Give it a disposable copy of the inputs.
#
# Requires shiny >= 1.5.0 (testServer).
#-------------------------------------------------------------------------------

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3) stop("Usage: R -f tests/run_shiny_reference.R --args <import|elt|yelt|visualisation> <parameters.csv> <original_app_dir>")
step    <- match.arg(args[1], c("import", "elt", "yelt", "visualisation"))
pfile   <- normalizePath(args[2])
app_dir <- normalizePath(args[3])

p <- read.csv(pfile, stringsAsFactors = FALSE, colClasses = "character", strip.white = TRUE, na.strings = character(0))
p <- p[nchar(p$PARAMETER) > 0 & substr(p$PARAMETER, 1, 1) != "#", ]
P <- setNames(p$VALUE, p$PARAMETER)
g <- function(name, default) if (name %in% names(P) && P[[name]] != "") P[[name]] else default
gb <- function(name, default) toupper(g(name, if (default) "TRUE" else "FALSE")) %in% c("T", "TRUE")
file_input <- function(path) if (path == "") NULL else data.frame(name = basename(path), size = file.size(path), type = "", datapath = path, stringsAsFactors = FALSE)

# DistributionS4 (internal package) not installed: server.R's library() call is
# intercepted and the same recoded fallback as the headless runner is attached.
this_file <- {
  a <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", grep("^--file=", a, value = TRUE))
  if (length(f) == 0 && "-f" %in% a) f <- a[which(a == "-f")[1] + 1]
  normalizePath(f[1])
}
if (!("DistributionS4" %in% rownames(installed.packages()))) {
  ref_fallback <- normalizePath(file.path(dirname(this_file), "..", "headless", "DistributionS4_fallback.R"))
  library <- function(package, ..., character.only = FALSE) {
    pkg <- if (character.only) package else as.character(substitute(package))
    if (identical(pkg, "DistributionS4")) {
      env <- new.env(parent = globalenv())
      sys.source(ref_fallback, envir = env)
      attach(env, name = "DistributionS4_fallback", warn.conflicts = FALSE)
      message("[reference] DistributionS4 not installed: recoded fallback loaded")
      return(invisible(NULL))
    }
    base::library(pkg, character.only = TRUE, ...)
  }
}

# Severity choices of the "Severity choice" tab (supplementation): same file
# as the headless run (LoBName, Dist), short or full Shiny labels.
dist_labels <- c("1/ NB - Lognormale", "2/ NB - Weibull", "3/ NB - Generalized Pareto", "4/ NB - Pareto Right Truncated")
dist_short  <- c("Lognormale", "Weibull", "Generalized Pareto", "Pareto Right Truncated")
dist_file   <- g("supplementation_distributions", "")
dist_table  <- if (dist_file != "") read.csv(dist_file, stringsAsFactors = FALSE, strip.white = TRUE) else NULL
dist_choice <- function(run_id, lob) {
  if (is.null(dist_table)) stop("A fitted LoB needs a choice: give supplementation_distributions in the parameter file")
  d <- dist_table$Dist[dist_table$LoBName == lob]
  if (length(d) != 1) stop("No single choice for ", lob, " in ", dist_file)
  if (d %in% dist_labels) d else dist_labels[match(d, dist_short)]
}

setwd(app_dir)                       # runApp() runs the app from its folder
suppressPackageStartupMessages(library(shiny))
if (packageVersion("shiny") < "1.5.0") stop("shiny >= 1.5.0 is needed for testServer")
source("ui.R")
if (step == "yelt" && gb("run_supplementation", FALSE)) {
  # Display bug of the original tool, patched IN MEMORY only (server.R is not
  # changed): update_tab_suppp() copies the r and p columns of lob_freq_info.csv
  # into the "Severity choice" table. With a Poisson frequency these columns do
  # not exist, the observer stops ("new columns would leave holes") and Shiny
  # closes the session before the choice tab is shown. The fit itself is done
  # before this point; only the display table is patched (NA instead of r, p).
  srv <- readLines("server.R", warn = FALSE)
  for (col in c("r", "p")) {
    old_line <- paste0("CSVgridview_lob_freq_info$", col)
    i <- which(trimws(sub("^temp\\[,[56]\\]= *", "", trimws(srv))) == old_line)
    if (length(i) != 1) stop("Display patch: line not found for column ", col)
    srv[i] <- sub(old_line, paste0("if (is.null(", old_line, ")) NA else ", old_line), srv[i], fixed = TRUE)
  }
  message("[reference] display patch applied to update_tab_suppp (Poisson frequency: no r, p columns)")
  eval(parse(text = srv, keep.source = FALSE), envir = globalenv())
} else {
  source("server.R")
}                                    # app_dir <<- getwd()
app <- shinyApp(ui = ui, server = server)

t0 <- Sys.time()
testServer(app, {
  # house tab: output folder (the Shiny folder browser returns a trailing "/")
  session$setInputs(house_output_global = paste0(sub("/+$", "", g("output_folder", "")), "/"))
  session$setInputs(house_button = 1)
  cat("Shiny reference output:", paste(input$house_output_global, UUID_output, sep = "/"), "\n")

  # start tab
  session$setInputs(start_choice_type = g("peril", "Terrorism"),
                    start_iso_name = g("entity_name", "AXA"),
                    start_currency = g("currency", "EUR"),
                    start_check_import = step == "import",
                    start_check_elt = step == "elt",
                    start_check_yelt = step == "yelt",
                    start_check_data_visualisation = step == "visualisation",
                    aoc_check = "No", aoc_1x_check = "No", FY_N_1_input = "",
                    file_Notus_Cube = file_input(g("notus_cube", "")))
  session$setInputs(start_launch = 1)

  if (step == "import") {
    session$setInputs(icd_expo_folder = g("exposure_folder", ""),
                      icd_iso2_clymene = g("clymene_peril_iso2", ""),
                      icd_site_file = g("site_file_split", "1e+06"),
                      icd_extraction_is = g("industrial_extraction_threshold", "1e+07"),
                      icd_conflag_peril = g("conflagration_peril", "Gaz leak"))
    session$setInputs(icd_button = 1)
    # Custom mapping: Shiny wrote the site mapping files into the exposure
    # folder; the user edits them there before clicking "Generate RData". The
    # edited files of mapping_folder replace them (same file names).
    if (g("mapping_folder", "") != "") {
      shiny_map <- file.path(normalizePath(g("exposure_folder", "")), "Segment_and_STEC_LoBs_mapping_r")
      pat <- "^Full_exposed_sites_list_for_segment_and_STEC_lob_mapping_.*[.]csv$"
      written <- list.files(shiny_map, pattern = pat)
      edited  <- list.files(g("mapping_folder", ""), pattern = pat)
      if (!setequal(written, edited)) stop("The edited mapping files do not match the files written by Shiny: ", paste(written, collapse = ", "))
      file.copy(file.path(g("mapping_folder", ""), edited), shiny_map, overwrite = TRUE)
      cat("[reference] edited mapping files copied into", shiny_map, "\n")
    }
    session$setInputs(load_mapped_data_button = 1)
  }

  if (step == "elt") {
    session$setInputs(elt_mapped_expo = g("mapped_exposure_folder", ""),
                      elt_area = g("area_folder", ""),
                      elt_dr_treshold = g("dr_threshold", "0.7"),
                      elt_area_grid = g("area_grid_resolution", "200"),
                      elt_multithread = g("threads", "0"),
                      elt_eachthread = g("job_size", "50"),
                      elt_number_tonnage = g("tonnage_resolution", "12"),
                      elt_indus_surface = g("industrial_site_surface", "200"),
                      elt_indus_grid = g("industrial_grid_resolution", "40"),
                      elt_conflag_peril = g("conflagration_peril", "Gaz leak"))
    session$setInputs(elt_button = 1)
  }

  if (step == "visualisation") {
    session$setInputs(start_visu_expo = gb("visualise_exposure", FALSE),
                      start_visu_ELT = gb("visualise_elt", FALSE),
                      start_visu_weight = gb("visualise_weighted_maps", FALSE),
                      elt_visu_conflag_peril = g("elt_conflagration_type", "Gaz leak"),
                      data_visu_mapped_expo = g("mapped_exposure_folder", ""),
                      data_visu_area = g("area_folder", ""),
                      data_visu_elt = g("elt_folder", ""),
                      visu_weight_ref = file_input(g("weight_referential_file", "")))
    session$setInputs(data_visu_button = 1)
  }

  if (step == "yelt") {
    # read before the click: without supplementation, report_downsizing.R ends
    # with rm(list=ls(all=TRUE)), which also removes g() and gb()
    run_supp <- gb("run_supplementation", FALSE)
    session$setInputs(yelt_area = g("area_folder", ""),
                      yelt_hazard = g("hazard_folder", ""),
                      yelt_elt = g("elt_folder", ""),
                      yelt_severity_floor = g("severity_floor", "0"),
                      yelt_pgf = g("pgf", "0"),
                      yelt_pea = g("pea", "0"),
                      yelt_drq = g("dqr", "0"),
                      yelt_number_trial = g("yelt_trials", "5e+05"),
                      yelt_simulated_losses = g("loss_materiality_threshold", "50000"),
                      yelt_weighting = g("weighting", "0"),
                      yelt_interpolation_type = g("interpolation", "linear"),
                      yelt_loss_supp = gb("run_supplementation", FALSE),
                      yelt_correl_miss_factors = g("mf_correlation", "0.00"),
                      yelt_save_full = gb("save_full_yelt", FALSE),
                      event_id_start = g("start_event_id", "1"),
                      yelt_mapping_clymene = file_input(g("mapping_clymene_file", "")),
                      yelt_weight_ref = file_input(g("weight_referential_file", "")))
    session$setInputs(yelt_button = 1)

    if (run_supp) {
      # "Supplementation" tab
      session$setInputs(suppf_format = g("supplementation_format", "English"),
                        suppf_correlation = g("supplementation_correlation", "0.75"),
                        suppf_supp_folder = g("supplementation_folder", ""))
      session$setInputs(suppf_button = 1)

      # "Severity choice" tab: shown for each fitted LoB until the end of the
      # run. report_downsizing.R ends with rm(list=ls(all=TRUE)), so the run is
      # over when LoB_step1 no longer exists.
      clicks <- 0
      while (exists("LoB_step1") && exists("lob_names_fit") && LoB_step1 >= 1 && LoB_step1 <= length(lob_names_fit)) {
        clicks <- clicks + 1
        if (clicks > 1000) stop("Supplementation: too many choices requested")
        run_id <- names(Zones_simu_results)[run_indice]
        lob    <- lob_names_fit[LoB_step1]
        ch     <- dist_choice(run_id, lob)
        cat("[reference] Severity choice for", lob, "(", run_id, "):", ch, "\n")
        session$setInputs(suppp_distribution = ch)
        session$setInputs(suppp_button = clicks)
      }
    }
  }
})
# (t0 is gone after a YELT: report_downsizing.R ends with rm(list=ls(all=TRUE)))
if (exists("t0")) cat("Shiny reference run time:", round(as.numeric(Sys.time()) - as.numeric(t0), 1), "secs\n") else cat("Shiny reference run done\n")
