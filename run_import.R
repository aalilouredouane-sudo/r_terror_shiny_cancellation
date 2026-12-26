#-------------------------------------------------------------------------------
# Step 1 - Import Clymene data (headless replacement of the "Import" tab)
#
# Usage:  Rscript run_import.R <parameters_import.csv>
#
# mapping_mode = default (recommended, one pass)
#   Reads the Clymene o-files, writes the site mapping files with their default
#   SEGMENT / STEC_LOB / MULTISITE values, then reads them back and saves
#   Inputs/Exposures/<entity>_<peril>_Model_inputs_ready.RData.
#   Same result as clicking "Generate RData" in Shiny without editing the files.
#
# mapping_mode = custom, pass 1 (mapping_folder empty)
#   Same as default but stops after writing the mapping files into
#   <output>/Segment_and_STEC_LoBs_mapping_r/. Copy that folder, edit it, then:
#
# mapping_mode = custom, pass 2 (mapping_folder and import_output_folder filled)
#   Resumes the pass-1 run (import_output_folder) and builds the RData from the
#   edited mapping files of mapping_folder.
#-------------------------------------------------------------------------------

hl_script_dir <- function() {
  a <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", grep("^--file=", a, value = TRUE))   # Rscript
  if (length(f) == 0 && "-f" %in% a) f <- a[which(a == "-f")[1] + 1]   # R -f
  if (length(f) == 0) stop("Run this script with Rscript or R -f")
  normalizePath(dirname(f[1]), winslash = "/")
}

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1) stop("Usage: Rscript run_import.R <parameters_import.csv>")

hl_app_dir <- hl_script_dir()
source(file.path(hl_app_dir, "headless", "common.R"))

hl_params <- hl_read_params(args[1])
hl_common <- hl_common_params(hl_params)

hl_expo_folder   <- hl_check_dir(hl_get(hl_params, "exposure_folder"), "exposure_folder")
hl_notus         <- hl_get(hl_params, "notus_cube", required = FALSE)
if (hl_notus != "") hl_check_file(hl_notus, "notus_cube")
hl_mapping_mode  <- hl_check_choice(hl_get(hl_params, "mapping_mode", required = FALSE, default = "default"),
                                    "mapping_mode", c("default", "custom"))
hl_mapping_folder <- hl_get(hl_params, "mapping_folder", required = FALSE)
hl_resume_folder  <- hl_get(hl_params, "import_output_folder", required = FALSE)
hl_pass2 <- hl_mapping_mode == "custom" && hl_mapping_folder != ""
if (hl_pass2) {
  hl_check_dir(hl_mapping_folder, "mapping_folder")
  hl_check_dir(hl_resume_folder, "import_output_folder")
  if (!file.exists(file.path(hl_resume_folder, "headless_import_state.RData"))) {
    stop("import_output_folder must be the output folder of the custom pass 1 (headless_import_state.RData not found)")
  }
}
if (hl_mapping_mode == "default" && hl_mapping_folder != "") {
  stop("mapping_folder is only used with mapping_mode = custom")
}
if (hl_common$peril_choice == "Conflagration") {
  hl_conflag <- hl_check_choice(hl_get(hl_params, "conflagration_peril"), "conflagration_peril",
                                c("Gaz leak", "Industrial site failure"))
}

hl_load_packages(hl_app_dir)
options(warn = -1)   # house_button

#---------------------------------------------------------- custom, pass 2 ----
if (hl_pass2) {
  hl_t0 <- Sys.time()
  hl_out <- normalizePath(hl_resume_folder, winslash = "/")
  hl_keep <- list(params = hl_params, out = hl_out, mapping = normalizePath(hl_mapping_folder, winslash = "/"), t0 = hl_t0)

  load(file.path(hl_out, "headless_import_state.RData"), envir = globalenv())
  # R options are not saved with the objects: restore those set by the tool
  # (e.g. datatable.integer64 = "character", read by fread in load_mapped_data.R)
  options(hl_saved_options)

  hl_con <- hl_start_log(hl_keep$out, "import_pass2")
  hl_copy_params(hl_keep$params, hl_keep$out)

  global_output     <- hl_keep$out
  mapping_data_path <- paste0(hl_keep$mapping, "/")
  cat("Edited mapping files read from:", mapping_data_path, "\n")

  # load_mapped_data_button
  source(paste0(app_dir, "/icd/1 - load_mapped_data.R"))

  hl_stop_log(hl_con, hl_keep$t0)
  quit(save = "no", status = 0)
}

#------------------------------------------------- default / custom pass 1 ----
hl_t0 <- Sys.time()
hl_o  <- hl_create_output(hl_common$output_root, c(hl_expo_folder, hl_notus, hl_app_dir))
UUID_output <- hl_o$UUID_output
hl_con <- hl_start_log(hl_o$global_output, "import")
hl_copy_params(hl_params, hl_o$global_output)

# start_launch (Import only)
hl_start_launch(app_dir = hl_app_dir, global_output = hl_o$global_output,
                entity_name = hl_common$entity_name, peril_choice = hl_common$peril_choice,
                local_currency = hl_common$local_currency,
                Import = TRUE, ELT = FALSE, YELT = FALSE, data_visu = FALSE,
                Notus_Cube = if (hl_notus == "") NULL else hl_notus)

# icd_button (server.R lines 364-408)
local({
  Import <<- TRUE
  ELT    <<- FALSE
  YELT   <<- FALSE

  if (peril_type == "CF") {
    Conflagration_peril <<- hl_conflag
  } else {
    Conflagration_peril <<- "Gaz leak"   # radio button default when the tab is not used
  }
  if (Conflagration_peril == "Gaz leak") {
    Conflagration_peril <<- 1
  } else {
    Conflagration_peril <<- 2
  }

  peril <<- hl_get(hl_params, "clymene_peril_iso2", required = FALSE)

  import_data_path <<- paste0(normalizePath(hl_expo_folder, "/"), "/")
  site_file_split  <<- as.integer(hl_get(hl_params, "site_file_split", required = FALSE, default = "1000000"))

  if (peril_type == "CF") {
    extraction_ind_sites <<- as.double(hl_get(hl_params, "industrial_extraction_threshold", required = FALSE, default = "10000000"))
  }

  elt_data_path  <<- import_data_path
  expo_data_path <<- ifelse(Import, import_data_path, elt_data_path)

  # headless: folder of the site mapping files, inside the run output
  mapping_data_path <<- paste0(global_output, "/Segment_and_STEC_LoBs_mapping_r/")

  source(paste0(app_dir, "/icd/1 - load_exposure_data_1.R"))
})

if (hl_mapping_mode == "default") {
  # load_mapped_data_button, files left untouched
  source(paste0(app_dir, "/icd/1 - load_mapped_data.R"))
  cat("\nRData ready in:", paste0(global_output, "/Inputs/Exposures"), "\n")
} else {
  hl_saved_options <- options()[c("datatable.integer64", "max.print", "scipen", "warn", "shiny.maxRequestSize")]
  hl_saved_options <- hl_saved_options[!vapply(hl_saved_options, is.null, logical(1))]
  save(list = ls(globalenv(), all.names = TRUE), file = paste0(global_output, "/headless_import_state.RData"), envir = globalenv())
  cat("\nCustom mapping, pass 1 done.\n")
  cat("1. Copy the folder", mapping_data_path, "to a folder of your choice and edit SEGMENT / STEC_LOB / MULTISITE.\n")
  cat("2. Run pass 2 with mapping_folder = <your edited folder> and import_output_folder =", global_output, "\n")
}

hl_stop_log(hl_con, hl_t0)
