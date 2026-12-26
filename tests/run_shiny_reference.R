#-------------------------------------------------------------------------------
# Reference run of the ORIGINAL Shiny tool, without a browser (shiny::testServer)
#
# Usage:
#   R -f tests/run_shiny_reference.R --args <step> <parameters.csv> <original_app_dir>
#     step             : import | elt | yelt
#     parameters.csv   : the SAME parameter file as the headless run
#     original_app_dir : a COPY of the original Shiny code (unmodified)
#
# The server function of the original tool is run with simulated clicks, using
# the input values of the parameter file (UI defaults otherwise). Each step is
# run in a new R process, like a new Shiny session.
#
# Warning: the original import step writes its mapping files INTO the exposure
# folder. Give it a disposable copy of the inputs.
#
# Requires shiny >= 1.5.0 (testServer).
#-------------------------------------------------------------------------------

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3) stop("Usage: R -f tests/run_shiny_reference.R --args <import|elt|yelt> <parameters.csv> <original_app_dir>")
step    <- match.arg(args[1], c("import", "elt", "yelt"))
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

setwd(app_dir)                       # runApp() runs the app from its folder
suppressPackageStartupMessages(library(shiny))
if (packageVersion("shiny") < "1.5.0") stop("shiny >= 1.5.0 is needed for testServer")
source("ui.R")
source("server.R")                   # app_dir <<- getwd()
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
                    start_check_data_visualisation = FALSE,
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

  if (step == "yelt") {
    if (gb("run_supplementation", FALSE)) stop("Supplementation is interactive in Shiny: not supported by this reference script yet")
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
  }
})
# (t0 is gone after a YELT: report_downsizing.R ends with rm(list=ls(all=TRUE)))
if (exists("t0")) cat("Shiny reference run time:", round(as.numeric(Sys.time()) - as.numeric(t0), 1), "secs\n") else cat("Shiny reference run done\n")
