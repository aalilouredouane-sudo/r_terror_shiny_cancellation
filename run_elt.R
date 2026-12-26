#-------------------------------------------------------------------------------
# Step 2 - ELT (replaces the "ELT" tab of Shiny, run without AoC)
#
# Usage:  Rscript run_elt.R <parameters_elt.csv>
#
# Reads the RData of step 1 (mapped_exposure_folder) and the areas
# (area_folder), and writes the stochastic loss tables (ELT) of every area in
# <output>/ELT/ELT_Central/.
#
# Console: the main steps. Log (headless_elt_log.txt): everything. The
# parallel workers print directly in the console.
#-------------------------------------------------------------------------------

# Folder of this script = folder of the tool (the runner can be run from anywhere).
hl_script_dir <- function() {
  a <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", grep("^--file=", a, value = TRUE))           # Rscript
  if (length(f) == 0 && "-f" %in% a) f <- a[which(a == "-f")[1] + 1]    # R -f
  if (length(f) == 0) stop("Run this script with Rscript or R -f")
  normalizePath(dirname(f[1]), winslash = "/")
}

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1) stop("Usage: Rscript run_elt.R <parameters_elt.csv>")

hl_app_dir <- hl_script_dir()
source(file.path(hl_app_dir, "headless", "common.R"))

#------------------------------------------------------------- parameters ----
# Every parameter is checked before anything is written.
hl_params <- hl_read_params(args[1])
hl_common <- hl_common_params(hl_params)

hl_mapped_expo <- hl_check_dir(hl_get(hl_params, "mapped_exposure_folder"), "mapped_exposure_folder")
hl_area        <- hl_check_dir(hl_get(hl_params, "area_folder"), "area_folder")
hl_tonnage     <- hl_check_choice(hl_get(hl_params, "tonnage_resolution", required = FALSE, default = "12"),
                                  "tonnage_resolution", c("as FY20", "8", "12", "25", "50", "100", "Unknown"))
if (hl_common$peril_choice == "Conflagration") {
  hl_conflag <- hl_check_choice(hl_get(hl_params, "conflagration_peril"), "conflagration_peril",
                                c("Gaz leak", "Industrial site failure"))
}
hl_check_numbers(hl_params, c("dr_threshold", "area_grid_resolution", "threads", "job_size",
                              "industrial_site_surface", "industrial_grid_resolution"))
if (length(list.files(hl_mapped_expo, pattern = "Model_inputs_ready.RData")) != 1) {
  stop("mapped_exposure_folder must contain exactly one *Model_inputs_ready.RData file: ", hl_mapped_expo)
}

message("TC headless - ELT - ", hl_common$peril_choice,
        if (hl_common$peril_choice == "Conflagration") paste0(" (", hl_conflag, ")") else "")
hl_step("Loading the R packages")
hl_load_packages(hl_app_dir)
options(warn = -1)   # as house_button in server.R

hl_t0 <- Sys.time()
hl_o  <- hl_create_output(hl_common$output_root, c(hl_mapped_expo, hl_area, hl_app_dir))
UUID_output <- hl_o$UUID_output
hl_start_log(hl_o$global_output, "elt", hl_t0)
hl_copy_params(hl_params, hl_o$global_output)

#----------------------------------------------------------- start_launch ----
# "Start" tab with only the ELT step ticked.
hl_start_launch(app_dir = hl_app_dir, global_output = hl_o$global_output,
                entity_name = hl_common$entity_name, peril_choice = hl_common$peril_choice,
                local_currency = hl_common$local_currency,
                Import = FALSE, ELT = TRUE, YELT = FALSE, data_visu = FALSE,
                Notus_Cube = NULL)

#------------------------------------------------------------- elt_button ----
# Same global variables as observeEvent(input$elt_button) in server.R
# (lines 453-545 and 992-1030, path without AoC), then the same scripts.
local({
  Import <<- FALSE
  ELT    <<- TRUE
  YELT   <<- FALSE

  Clymene_referential <<- ""
  if (Clymene_referential == "") {
    Clymene_referential  <<- paste0(app_dir, "/www/CLYMENE_REFERENCE_TABLES.xlsx")
    internal_referential <<- "Internal referential"
  }
  tmp_clymene_referential <<- Clymene_referential

  AOC   <<- "No"
  ELT1x <<- "No"

  new_geog_area           <<- hl_area
  new_DR_cap              <<- as.double(hl_get(hl_params, "dr_threshold", required = FALSE, default = "0.7"))
  new_sto_location_trials <<- as.double(hl_get(hl_params, "area_grid_resolution", required = FALSE, default = "200"))
  multicore_option        <<- as.double(hl_get(hl_params, "threads", required = FALSE, default = "0"))
  chunk1                  <<- as.double(hl_get(hl_params, "job_size", required = FALSE, default = "50"))
  new_TNT_sim_resolution  <<- hl_tonnage

  if (new_TNT_sim_resolution != "as FY20" & new_TNT_sim_resolution != "Unknown") {
    new_TNT_sim_resolution <<- as.integer(new_TNT_sim_resolution)
  }

  if (peril_type == "TE") {
    # only used for the industrial conflagration (Shiny defaults)
    new_industrial_site_range      <<- 200
    new_industrial_site_resolution <<- 40
  } else {
    new_industrial_site_range      <<- as.double(hl_get(hl_params, "industrial_site_surface", required = FALSE, default = "200"))
    new_industrial_site_resolution <<- as.double(hl_get(hl_params, "industrial_grid_resolution", required = FALSE, default = "40"))
    Conflagration_peril            <<- hl_conflag

    if (Conflagration_peril == "Gaz leak") {
      Conflagration_peril <<- 1
    } else {
      Conflagration_peril <<- 2
    }
  }

  elt_data_path <- hl_mapped_expo

  if (!exists("import_data_path")) {
    import_data_path <<- NULL
  }

  expo_data_path <<- ifelse(Import, import_data_path, elt_data_path)

  Input_parameters$VALUE[7]  <<- ifelse(peril_type == "TE", "", Conflagration_peril)
  Input_parameters$VALUE[8]  <<- new_DR_cap
  Input_parameters$VALUE[9]  <<- new_sto_location_trials
  Input_parameters$VALUE[10] <<- new_industrial_site_range
  Input_parameters$VALUE[11] <<- new_industrial_site_resolution
  Input_parameters$VALUE[12] <<- multicore_option
  Input_parameters$VALUE[13] <<- chunk1
  Input_parameters$VALUE[14] <<- new_TNT_sim_resolution

  geog_area                  <<- new_geog_area
  DR_cap                     <<- new_DR_cap
  sto_location_trials        <<- new_sto_location_trials
  TNT_sim_resolution         <<- new_TNT_sim_resolution
  industrial_site_range      <<- new_industrial_site_range
  industrial_site_resolution <<- new_industrial_site_resolution

  print("apply retreatment code")   # server.R messages, kept in the log

  id_run <<- "Central"

  print("Starting ELT without AOC")

  hl_step("Preparing the exposure and the areas")
  hl_source(paste0(app_dir, "/start/0 - functions_vulnerability.R"))
  hl_source(paste0(app_dir, "/elt/2 - retreatement_elt_first.R"))
  hl_source(paste0(app_dir, "/elt/2 - advance_inputs.R"))
  hl_step("Computing the ELT of every area (long step)")
  hl_source(paste0(app_dir, "/elt/2 - vulnerability_property.R"))
  hl_step("ELT ready in ", paste0(global_output, "/ELT/ELT_Central"))
})

hl_stop_log()
