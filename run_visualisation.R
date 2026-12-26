#-------------------------------------------------------------------------------
# Data visualisation (headless replacement of the "Data visualisation" tab)
#
# Usage:  Rscript run_visualisation.R <parameters_visualisation.csv>
#
# Exposure maps, ELT cost per TNT charts and Terrorism weighted maps.
#-------------------------------------------------------------------------------

hl_script_dir <- function() {
  a <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", grep("^--file=", a, value = TRUE))   # Rscript
  if (length(f) == 0 && "-f" %in% a) f <- a[which(a == "-f")[1] + 1]   # R -f
  if (length(f) == 0) stop("Run this script with Rscript or R -f")
  normalizePath(dirname(f[1]), winslash = "/")
}

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1) stop("Usage: Rscript run_visualisation.R <parameters_visualisation.csv>")

hl_app_dir <- hl_script_dir()
source(file.path(hl_app_dir, "headless", "common.R"))

hl_params <- hl_read_params(args[1])
hl_common <- hl_common_params(hl_params)

hl_visu_expo   <- hl_get_bool(hl_params, "visualise_exposure", default = FALSE)
hl_visu_elt    <- hl_get_bool(hl_params, "visualise_elt", default = FALSE)
hl_visu_weight <- hl_get_bool(hl_params, "visualise_weighted_maps", default = FALSE)
if (!(hl_visu_expo || hl_visu_elt || hl_visu_weight)) stop("Nothing to do: set at least one visualise_* parameter to TRUE")

hl_mapped_expo <- hl_get(hl_params, "mapped_exposure_folder", required = hl_visu_expo)
hl_area        <- hl_get(hl_params, "area_folder", required = hl_visu_expo || hl_visu_weight)
hl_elt         <- hl_get(hl_params, "elt_folder", required = hl_visu_elt || hl_visu_weight)
hl_weight      <- hl_get(hl_params, "weight_referential_file", required = FALSE)
for (p in c(hl_mapped_expo, hl_area, hl_elt)) if (p != "") hl_check_dir(p, p)
if (hl_weight != "") hl_check_file(hl_weight, "weight_referential_file")
hl_elt_type <- hl_check_choice(hl_get(hl_params, "elt_conflagration_type", required = FALSE, default = "Gaz leak"),
                               "elt_conflagration_type", c("Gaz leak", "Industrial site failure"))

hl_load_packages(hl_app_dir)
options(warn = -1)   # house_button

hl_t0 <- Sys.time()
hl_o  <- hl_create_output(hl_common$output_root, c(hl_mapped_expo, hl_area, hl_elt, hl_weight, hl_app_dir))
UUID_output <- hl_o$UUID_output
hl_con <- hl_start_log(hl_o$global_output, "visualisation")
hl_copy_params(hl_params, hl_o$global_output)

# start_launch (data visualisation only)
hl_start_launch(app_dir = hl_app_dir, global_output = hl_o$global_output,
                entity_name = hl_common$entity_name, peril_choice = hl_common$peril_choice,
                local_currency = hl_common$local_currency,
                Import = FALSE, ELT = FALSE, YELT = FALSE, data_visu = TRUE,
                Notus_Cube = NULL)

# data_visu_button (server.R lines 2044-2139)
local({
  suppressWarnings(rm(peril)) # to avoid problems if runned several time on different perils.

  dir.create(paste0(global_output, "/Inputs"))

  weight_referential <<- hl_weight      # "" when no file, as in Shiny

  expo_data_path <<- hl_mapped_expo
  area_data_path <<- hl_area
  ELT_data_path  <<- hl_elt

  if (!exists("peril")) {
    if (peril_type == "TE") {
      peril <<- "TE"
    } else {
      peril <<- "CF"
    }
  }

  source(paste0(app_dir, "/start/0 - functions_load_gross_clymene_exposure.R"))
  source(paste0(app_dir, "/start/0 - functions_vulnerability.R"))

  if (hl_visu_expo) {
    source(paste0(app_dir, "/data_visualisation/4 - inputs_exposure_visualisation_retreatment.R"))
    source(paste0(app_dir, "/data_visualisation/4 - exposure_visualisation.R"))
  }

  if (hl_visu_elt & (peril == "TE" | (peril == "CF" & hl_elt_type == "Gaz leak"))) {
    source(paste0(app_dir, "/data_visualisation/4 - inputs_ELT_visualisation_retreatment.R"))
    source(paste0(app_dir, "/data_visualisation/4 - TNT_cost_visualisation.R"))
  }

  if (hl_visu_elt & (peril == "CF" & hl_elt_type == "Industrial site failure")) {
    source(paste0(app_dir, "/data_visualisation/4 - inputs_ELT_visualisation_retreatment.R"))
    source(paste0(app_dir, "/data_visualisation/4 - TNT_cost_visualisation_indus.R"))
  }

  if (hl_visu_weight & peril == "TE") {
    source(paste0(app_dir, "/data_visualisation/4 - inputs_weighted_map_visualisation_retreatment.R"))
    source(paste0(app_dir, "/data_visualisation/4 - weighted_maps_visualisation.R"))
  }

  print("Data visualisation run is now over")
})

hl_stop_log(hl_con, hl_t0)
