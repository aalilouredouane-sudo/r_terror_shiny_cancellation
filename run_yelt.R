#-------------------------------------------------------------------------------
# Step 3 - YELT (headless replacement of the "YELT", "Supplementation" and
#          "Severity choice" tabs, run without AoC)
#
# Usage:  Rscript run_yelt.R <parameters_yelt.csv>
#
# Without supplementation: one pass (simulation, downsizing, catfiles, report).
#
# With supplementation (run_supplementation = TRUE): one pass too. The severity
# distribution of each fitted LoB (the LoBs of Multiline_loss_scenarios.csv) is
# known in advance and given by the supplementation_distributions file, one row
# per LoB, columns LoBName,Dist (format of the AoC Input_supplementation_dist.csv).
# It replaces the choice made by the user in the Shiny "Severity choice" tab.
# Dist: Lognormale | Weibull | Generalized Pareto | Pareto Right Truncated
# (the Shiny labels, e.g. "2/ NB - Weibull", are accepted too).
# The file is checked before the simulation. The fit diagnostics of each LoB
# are kept in <output>/Supplementation_fit/<RunID>/<LoB>/.
#-------------------------------------------------------------------------------

hl_script_dir <- function() {
  a <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", grep("^--file=", a, value = TRUE))   # Rscript
  if (length(f) == 0 && "-f" %in% a) f <- a[which(a == "-f")[1] + 1]   # R -f
  if (length(f) == 0) stop("Run this script with Rscript or R -f")
  normalizePath(dirname(f[1]), winslash = "/")
}

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1) stop("Usage: Rscript run_yelt.R <parameters_yelt.csv>")

hl_app_dir <- hl_script_dir()
source(file.path(hl_app_dir, "headless", "common.R"))

hl_params <- hl_read_params(args[1])
hl_common <- hl_common_params(hl_params)

hl_elt     <- hl_check_dir(hl_get(hl_params, "elt_folder"), "elt_folder")
hl_area    <- hl_check_dir(hl_get(hl_params, "area_folder"), "area_folder")
hl_hazard  <- hl_check_dir(hl_get(hl_params, "hazard_folder"), "hazard_folder")
hl_mapping <- hl_check_file(hl_get(hl_params, "mapping_clymene_file"), "mapping_clymene_file")
hl_weight  <- hl_get(hl_params, "weight_referential_file", required = FALSE)
if (hl_weight != "") hl_check_file(hl_weight, "weight_referential_file")
hl_weighting <- hl_check_choice(hl_get(hl_params, "weighting", required = FALSE, default = "0"), "weighting", c("0", "1", "2"))
hl_interp    <- hl_check_choice(hl_get(hl_params, "interpolation", required = FALSE, default = "linear"), "interpolation",
                                c("linear", "spline", "x_log_linear"))
hl_run_supp  <- hl_get_bool(hl_params, "run_supplementation", default = FALSE)

if (hl_run_supp) {
  hl_supp_folder <- hl_check_dir(hl_get(hl_params, "supplementation_folder"), "supplementation_folder")
  hl_supp_format <- hl_check_choice(hl_get(hl_params, "supplementation_format", required = FALSE, default = "English"),
                                    "supplementation_format", c("English", "French", "German"))
  hl_supp_dist_file <- hl_get(hl_params, "supplementation_distributions", required = FALSE)
  if (hl_supp_dist_file != "") hl_check_file(hl_supp_dist_file, "supplementation_distributions")
} else {
  hl_supp_folder <- ""
  hl_supp_dist_file <- ""
}

hl_load_packages(hl_app_dir)
options(warn = -1)   # house_button

#--------------------------------------------- severity distribution choices ---
# Radio button choices of the Shiny "Severity choice" tab (ui.R line 1176).
hl_dist_labels <- c("1/ NB - Lognormale", "2/ NB - Weibull", "3/ NB - Generalized Pareto", "4/ NB - Pareto Right Truncated")
hl_dist_short  <- c("Lognormale", "Weibull", "Generalized Pareto", "Pareto Right Truncated")

hl_read_dist_choices <- function(path) {
  d <- read.csv(path, stringsAsFactors = FALSE, colClasses = "character", strip.white = TRUE)
  if (!all(c("LoBName", "Dist") %in% colnames(d))) stop("supplementation_distributions must have the columns LoBName and Dist: ", path)
  dup <- unique(d$LoBName[duplicated(d$LoBName)])
  if (length(dup) > 0) stop("LoB(s) given more than once in ", path, ": ", paste(dup, collapse = ", "))
  lab <- ifelse(d$Dist %in% hl_dist_labels, d$Dist, hl_dist_labels[match(d$Dist, hl_dist_short)])
  bad <- d$Dist[is.na(lab)]
  if (length(bad) > 0) {
    stop("Unknown distribution(s) in ", path, ": ", paste(unique(bad), collapse = ", "),
         ". Allowed: ", paste(c(hl_dist_short, hl_dist_labels), collapse = " | "))
  }
  d$Label <- lab
  d
}

# Fitted LoBs, read as supplementation/3 - datatreatment.R does: the LoBs of
# Multiline_loss_scenarios.csv that are in the correlation matrix.
hl_fitted_lobs <- function(folder, format) {
  f <- file.path(folder, "Multiline_loss_scenarios.csv")
  if (!file.exists(f)) return(character(0))
  sep <- if (format == "English") "," else ";"
  dec <- if (format == "French") "," else "."
  scen <- read.table(f, header = TRUE, sep = sep, dec = dec, colClasses = "character")
  corr <- read.table(file.path(folder, "Multiline_severity_correlation_matrix.csv"), header = TRUE, row.names = 1,
                     sep = sep, dec = dec, colClasses = "character")
  intersect(colnames(corr), scen[, 1])
}

# Distribution given for a fitted LoB.
hl_get_dist_choice <- function(lob) {
  hit <- hl_dist_choices$Label[hl_dist_choices$LoBName == lob]
  if (length(hit) != 1) stop("No distribution given for the fitted LoB '", lob, "' in supplementation_distributions")
  hit
}

# Checked before the simulation: every fitted LoB needs a distribution.
hl_dist_choices <- NULL
if (hl_run_supp) {
  hl_fit_lobs <- hl_fitted_lobs(hl_supp_folder, hl_supp_format)
  if (length(hl_fit_lobs) > 0) {
    if (hl_supp_dist_file == "") {
      stop("The supplementation fits these LoBs: ", paste(hl_fit_lobs, collapse = ", "),
           ". Give their severity distribution in a file (columns LoBName,Dist) with the parameter supplementation_distributions.")
    }
    hl_dist_choices <- hl_read_dist_choices(hl_supp_dist_file)
    miss <- setdiff(hl_fit_lobs, hl_dist_choices$LoBName)
    if (length(miss) > 0) stop("No distribution given in ", hl_supp_dist_file, " for the fitted LoB(s): ", paste(miss, collapse = ", "))
    extra <- setdiff(hl_dist_choices$LoBName, hl_fit_lobs)
    if (length(extra) > 0) cat("Note: not fitted in this run, ignored:", paste(extra, collapse = ", "), "\n")
  }
}

hl_t0 <- Sys.time()
hl_o  <- hl_create_output(hl_common$output_root,
                          c(hl_elt, hl_area, hl_hazard, hl_mapping, hl_weight, hl_supp_folder, hl_supp_dist_file, hl_app_dir))
UUID_output <- hl_o$UUID_output
hl_con <- hl_start_log(hl_o$global_output, "yelt")
hl_copy_params(hl_params, hl_o$global_output)

# start_launch (YELT only)
hl_start_launch(app_dir = hl_app_dir, global_output = hl_o$global_output,
                entity_name = hl_common$entity_name, peril_choice = hl_common$peril_choice,
                local_currency = hl_common$local_currency,
                Import = FALSE, ELT = FALSE, YELT = TRUE, data_visu = FALSE,
                Notus_Cube = NULL)

hl_persist()   # survive the rm(list=ls(all=TRUE)) of report_downsizing.R

#----------------------------------------------------------- yelt_button -------
# server.R lines 1050-1125 and 1972-2040 (non-AoC path)
local({
  Import <<- FALSE
  ELT    <<- FALSE
  YELT   <<- TRUE

  AOC   <<- "No"
  ELT1x <<- "No"

  Clymene_referential <<- ""
  if (Clymene_referential == "") {
    Clymene_referential  <<- paste0(app_dir, "/www/CLYMENE_REFERENCE_TABLES.xlsx")
    internal_referential <<- "Internal referential"
  }
  tmp_clymene_referential <<- Clymene_referential

  new_geog_area                 <<- hl_area
  new_hazard_gen                <<- hl_hazard
  new_elt_data_path             <<- hl_elt
  new_expo_data_path            <<- hl_elt
  new_TNT_floor                 <<- as.double(hl_get(hl_params, "severity_floor", required = FALSE, default = "0"))
  new_adj_factor_1              <<- as.double(hl_get(hl_params, "pgf", required = FALSE, default = "0"))
  new_adj_factor_2              <<- as.double(hl_get(hl_params, "pea", required = FALSE, default = "0"))
  new_adj_factor_3              <<- as.double(hl_get(hl_params, "dqr", required = FALSE, default = "0"))
  new_DQR_factor                <<- (1 + new_adj_factor_1) * (1 + new_adj_factor_2) * (1 + new_adj_factor_3)
  new_YELT_trial_full_size      <<- as.double(hl_get(hl_params, "yelt_trials", required = FALSE, default = "500000"))
  new_loss_materiality_treshold <<- as.double(hl_get(hl_params, "loss_materiality_threshold", required = FALSE, default = "50000"))
  new_enable_weights            <<- as.integer(hl_weighting)
  new_YELT_interpolation        <<- hl_interp
  new_Run_supplementation       <<- hl_run_supp
  new_mf_correlation            <<- as.double(hl_get(hl_params, "mf_correlation", required = FALSE, default = "0.00"))
  save_YELT_full_size           <<- hl_get_bool(hl_params, "save_full_yelt", default = FALSE)
  new_start_event_id            <<- as.integer(hl_get(hl_params, "start_event_id", required = FALSE, default = "1"))

  new_expo_data_path <<- ifelse(Import, import_data_path, new_elt_data_path)

  Input_parameters$VALUE[15] <<- new_TNT_floor
  Input_parameters$VALUE[16] <<- new_adj_factor_1
  Input_parameters$VALUE[17] <<- new_adj_factor_2
  Input_parameters$VALUE[18] <<- new_adj_factor_3
  Input_parameters$VALUE[19] <<- new_DQR_factor
  Input_parameters$VALUE[20] <<- new_YELT_trial_full_size
  Input_parameters$VALUE[21] <<- new_enable_weights
  Input_parameters$VALUE[22] <<- new_loss_materiality_treshold
  Input_parameters$VALUE[23] <<- new_Run_supplementation
  Input_parameters$VALUE[24] <<- new_mf_correlation
  Input_parameters$VALUE[26] <<- new_YELT_interpolation

  id_run <<- "Central"

  print("Start YELT without AoC")

  geog_area                 <<- new_geog_area
  hazard_gen                <<- new_hazard_gen
  elt_data_path             <<- new_elt_data_path
  expo_data_path            <<- new_expo_data_path
  TNT_floor                 <<- new_TNT_floor
  adj_factor_1              <<- new_adj_factor_1
  adj_factor_2              <<- new_adj_factor_2
  adj_factor_3              <<- new_adj_factor_3
  DQR_factor                <<- new_DQR_factor
  YELT_trial_full_size      <<- new_YELT_trial_full_size
  loss_materiality_treshold <<- new_loss_materiality_treshold
  enable_weights            <<- new_enable_weights
  YELT_interpolation        <<- new_YELT_interpolation
  Run_supplementation       <<- new_Run_supplementation
  mf_correlation            <<- new_mf_correlation

  # input$yelt_mapping_clymene$datapath / input$yelt_weight_ref$datapath
  mapping_clymene_catfile <<- hl_mapping
  weight_referential      <<- hl_weight      # "" when no file, as in Shiny

  expo_data_path <<- ifelse(Import, import_data_path, elt_data_path)
  start_event_id <<- new_start_event_id

  source(paste0(app_dir, "/yelt/3 - random_loss_generatorF.R"))
  if (expo_pretreatment == -2) {
    source(paste0(app_dir, "/yelt/3 - retreatement_yelt_first.R"))
  }
  source(paste0(app_dir, "/yelt/3 -load_hazard_generators.R"))
  source(paste0(app_dir, "/yelt/3 - yelt_generation.R"))

  if (Run_supplementation) {
    source(paste0(app_dir, "/supplementation/3 - generalfunctions.R"))
    # Shiny then shows the supplementation tab: see below
  } else {
    source(paste0(app_dir, "/yelt/3 - report_downsizing_functions.R"))
    source(paste0(app_dir, "/yelt/3 - report_downsizing.R"))
    print("YELT Done")
  }
})

#------------------------------------------------------- supplementation -------
if (hl_run_supp) {   # (report_downsizing.R removes Run_supplementation: see hl_persist)

  hl_waiting      <- FALSE        # TRUE when Shiny would wait for the "Severity choice" button
  hl_done         <- FALSE

  hl_fit_dir <- paste0(global_output, "/Supplementation_fit")

  # Replaces update_tab_suppp + showTab: Shiny displays the fit diagnostics of
  # the LoB and waits for the user's choice.
  hl_tab_suppp <- function(run_indice, LoB_step, lob_names_fit) {
    run_id <- names(Zones_simu_results)[run_indice]
    lob    <- lob_names_fit[LoB_step]
    # keep the diagnostics of this LoB (Shiny overwrites them for the next LoB)
    src <- paste0(global_output, "/Outputs/2.Severity/Supp_", id_run, "/")
    dst <- paste0(hl_fit_dir, "/", run_id, "/", lob)
    dir.create(dst, recursive = TRUE, showWarnings = FALSE)
    file.copy(paste0(src, c("fitting_errors.csv", "lob_freq_info.csv", "fitted_models.jpeg", "Scenarios.jpeg")), dst, overwrite = TRUE)
    hl_waiting <<- TRUE
  }

  # supplementation_action (server.R lines 2343-2471, non-AoC)
  supplementation_action <- function() {

    if (run_indice <= length(Zones_simu_results) & LoB_step1 == 0 & LoB_step2 == 0) {

      source(paste0(app_dir, "/supplementation/3 - fit_frequency.R"))
      source(paste0(app_dir, "/supplementation/3 - fit_scenar_param.R"))

      if (exists("LoB_step1temp")) {
        LoB_step1 <<- LoB_step1temp
      }
      if (exists("LoB_step2temp")) {
        LoB_step2 <<- LoB_step2temp
      }

      source(paste0(app_dir, "/supplementation/3 - fit_scenar_poisson.R"))
      source(paste0(app_dir, "/supplementation/3 - fit_scenar_negbin.R"))
      source(paste0(app_dir, "/supplementation/3 - scenar_graphicalfunctions.R"))
    }

    if (LoB_step1 != 0) {
      if (LoB_step1 <= length(lob_names_fit)) {
        source(paste0(app_dir, "/supplementation/3 - fit_scenar.R"))
        hl_tab_suppp(run_indice, LoB_step1, lob_names_fit)
      }
    }

    if (LoB_step1 > length(lob_names_fit)) {
      run_indice <<- run_indice + 1
      LoB_step1  <<- 0
    }

    if (run_indice > length(Zones_simu_results) & LoB_step1 == 0) {
      # update_tab_suppp(): display only
      run_indice <<- run_indice - 1

      source(paste0(app_dir, "/supplementation/3 - save_inputs.R"))
      source(paste0(app_dir, "/supplementation/3 - random_loss_generator.R"))
      source(paste0(app_dir, "/yelt/3 - report_downsizing_functions.R"))
      source(paste0(app_dir, "/yelt/3 - report_downsizing.R"))
      print("YELT Done")
      hl_done <<- TRUE
    }
  }

  # suppp_button (server.R lines 2278-2340), choice = input$suppp_distribution
  hl_suppp_button <- function(choice) {
    hl_waiting <<- FALSE
    if (LoB_step1 != 0) {

      LoB_tmp$Distribution <<- choice
      LoB_tmp$Sev          <- fits[[as.integer(substr(LoB_tmp$Distribution, 1, 1))]]$Sev
      LoB_tmp              <<- LoB_tmp

      write.distr(LoB_tmp$Sev, paste(global_output, paste0("/Outputs/2.Severity/Supp_", id_run, "/Severity_"), LoB_tmp$LoB, ".csv", sep = ""), sep = ",", dec = ".", type = "liability")

      LoB_tmp$fits              <<- fits
      I.Severity$Scenarios$LoBs <<- c(I.Severity$Scenarios$LoBs, list(LoB_tmp))
      LoB_tmp                   <<- LoB_tmp

      if (id_run == "Central") {
        Input_parameters <<- Summary_of_Input_parameters.addNew(Input_parameters, c(paste("Choosen Severity Scenario Model for", LoB_tmp$LoB, sep = " ")), c(LoB_tmp$Distribution))
      }

      destroy(c("fits", "tmp_error", "lob_freq_info"))
      print(paste("Severity calibration LoB:", LoB_tmp$LoB, "completed.", sep = " "))

      LoB_step1 <<- LoB_step1 + 1

      supplementation_action()

    } else {
      source(paste0(app_dir, "/supplementation/3 - fit_frequency.R"))
      source(paste0(app_dir, "/supplementation/3 - fit_scenar_param.R"))
      source(paste0(app_dir, "/supplementation/3 - fit_scenar_poisson.R"))
      source(paste0(app_dir, "/supplementation/3 - fit_scenar_negbin.R"))
      source(paste0(app_dir, "/supplementation/3 - scenar_graphicalfunctions.R"))
      print("Supplementation done.")
    }
  }

  hl_clicks <- 0
  hl_persist("supplementation_action")   # the server function's objects survive the wipe in Shiny

  # suppf_button (server.R lines 2142-2275, non-AoC)
  local({
    set.seed(0)

    O.Main <- list()

    Input.format  <<- hl_supp_format
    I.Main$Folder <<- hl_supp_folder

    new_Input.format      <<- Input.format
    new_suppf_supp_folder <<- I.Main$Folder

    dir.create(paste0(global_output, paste0("/Inputs/Supp/Supp_", id_run)), recursive = T)
    file.copy(paste(I.Main$Folder, dir(I.Main$Folder, pattern = ".csv"), sep = "/"), paste0(global_output, paste0("/Inputs/Supp/Supp_", id_run)), overwrite = TRUE)

    I.Main        <<- I.Main
    corr_prop_oth <<- as.double(hl_get(hl_params, "supplementation_correlation", required = FALSE, default = "0.75"))

    new_corr_prop_oth <<- corr_prop_oth

    if (id_run == "Central") {
      Input_parameters$VALUE[27] <- corr_prop_oth
      Input_parameters$VALUE[28] <- Input.format
      Input_parameters           <<- Input_parameters
    }

    GP       <<- list(input = NULL)
    GP$input <- switch(Input.format,
                       "English" = list(sep = ",", dec = "."),
                       "French"  = list(sep = ";", dec = ","),
                       "German"  = list(sep = ";", dec = "."))
    GP       <<- GP

    print("Supplementation user parameters filled")

    source(paste0(app_dir, "/supplementation/3 - datatreatment.R"))

    run_indice <<- 1
    LoB_step1  <<- 0
    LoB_step2  <<- 0

    supplementation_action()

    if (LoB_step2 > 0) {
      while (LoB_step2 <= length(lob_names_custom)) {
        source(paste0(app_dir, "/supplementation/3 - fit_custom.R"))
        LoB_step2 <<- LoB_step2 + 1
      }

      source(paste0(app_dir, "/supplementation/3 - save_inputs.R"))
      source(paste0(app_dir, "/supplementation/3 - random_loss_generator.R"))
      source(paste0(app_dir, "/yelt/3 - report_downsizing_functions.R"))
      source(paste0(app_dir, "/yelt/3 - report_downsizing.R"))
      print("YELT Done")
      hl_done <<- TRUE
    }
  })

  # "Severity choice" tab: the distribution of the file is clicked for each fitted LoB.
  while (hl_waiting && !hl_done) {
    hl_clicks <<- hl_clicks + 1
    if (hl_clicks > 10000) stop("Supplementation: too many choices requested")
    run_id <- names(Zones_simu_results)[run_indice]
    lob    <- lob_names_fit[LoB_step1]
    ch     <- hl_get_dist_choice(lob)
    cat("Severity choice for", lob, "(", run_id, "):", ch, "\n")
    hl_suppp_button(ch)
  }

  if (!hl_done) {
    cat("\nWARNING: the supplementation did not reach the simulation step.\n",
        "This is the Shiny behaviour with several RunIDs: after the last LoB of a RunID,\n",
        "the next RunID is never fitted. RunID reached:", run_indice, "of", length(Zones_simu_results), "\n")
  }
}

hl_stop_log(hl_con, hl_t0)
