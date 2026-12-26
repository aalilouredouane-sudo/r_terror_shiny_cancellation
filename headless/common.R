#-------------------------------------------------------------------------------
# Headless runner - shared helpers
#
# Replaces what the Shiny server did around the calculation scripts:
#   - package loading (same list and order as server.R),
#   - reading the run parameters from a PARAMETER,VALUE csv file,
#   - creation of the timestamped output folder (house_button),
#   - "start_launch" initialisation, shared by every run.
#
# The calculation scripts themselves (start/, icd/, elt/, yelt/,
# supplementation/, data_visualisation/) are sourced unchanged, in the same
# order and with the same global variables as the Shiny server.
#-------------------------------------------------------------------------------

#---------------------------------------------------------------- packages ----
# Same list and same attach order as server.R (line 3), so that function
# masking between packages is identical.
hl_required_packages <- c("uuid","bigstatsr","bit64","compiler","data.table","DistributionS4","doParallel","doSNOW","dplyr","DT","evir","fastmap","flexdashboard","foreach","ggplot2","gridExtra","htmlwidgets","leaflet","maps","matrixcalc","openxlsx","parallel",
                          "raster","RColorBrewer","readxl","rlist","rmarkdown","rstudioapi","SearchTrees","shiny","shinycssloaders","shinyFiles","shinythemes","shinyWidgets","sp","sqldf","stringr")

hl_load_packages <- function(app_dir) {
  # The tool runs in production on R 3.5.2 (data.table 1.12.8). Newer versions
  # change some behaviours used by the scripts, e.g. with
  # options(datatable.integer64="character") (start/0 - inialization_variable.R),
  # data.table >= 1.14 reads an ELT loss column whose first rows are all 0 as
  # text, and the YELT interpolation fails.
  if (getRversion() >= "3.6.0") {
    hl_warn("R ", getRversion(), " is used; the reference version of the tool is R 3.5.2. Results or behaviour may differ.")
  }
  installed <- rownames(installed.packages())
  missing   <- setdiff(hl_required_packages, c(installed, "DistributionS4"))
  if (length(missing) > 0) {
    stop("Missing R packages: ", paste(missing, collapse = ", "))
  }
  # warnings while loading (e.g. masked functions, X11 not available) go to the
  # log, not to the console
  hl_load_warnings <<- character(0)
  withCallingHandlers(hl_attach_packages(app_dir, installed),
                      warning = function(w) {
                        hl_load_warnings <<- c(hl_load_warnings, conditionMessage(w))
                        invokeRestart("muffleWarning")
                      })
  # server.R line 9 (shiny.maxRequestSize is irrelevant without Shiny)
  options(scipen = 20)
}

hl_attach_packages <- function(app_dir, installed) {
  for (p in hl_required_packages) {
    if (p == "DistributionS4" && !("DistributionS4" %in% installed)) {
      # Internal AXA package not available: load the recoded functions of the
      # multiline tool instead, in their own environment (like a package), so
      # that their helpers (qgpd, qpareto...) do not mask evir functions.
      fallback <- file.path(app_dir, "headless", "DistributionS4_fallback.R")
      env <- new.env(parent = globalenv())
      sys.source(fallback, envir = env)
      attach(env, name = "DistributionS4_fallback", warn.conflicts = FALSE)
      hl_warn("DistributionS4 is not installed: the recoded fallback is used (", fallback, ").")
      next
    }
    suppressPackageStartupMessages(library(p, character.only = TRUE))
  }
}
hl_load_warnings <- character(0)

#-------------------------------------------------------------- parameters ----
# Parameter file: csv with columns PARAMETER,VALUE (other columns ignored).
# Lines whose PARAMETER starts with '#' are comments. Values are kept as text,
# exactly like Shiny textInput values, and converted by the run scripts the
# same way server.R did (as.double, as.integer...).
hl_read_params <- function(path) {
  if (!file.exists(path)) stop("Parameter file not found: ", path)
  p <- read.csv(path, stringsAsFactors = FALSE, colClasses = "character",
                strip.white = TRUE, na.strings = character(0))
  if (!all(c("PARAMETER", "VALUE") %in% colnames(p))) {
    stop("Parameter file must have the columns PARAMETER and VALUE: ", path)
  }
  p <- p[nchar(p$PARAMETER) > 0 & substr(p$PARAMETER, 1, 1) != "#", ]
  dup <- p$PARAMETER[duplicated(p$PARAMETER)]
  if (length(dup) > 0) stop("Duplicated parameters in ", path, ": ", paste(dup, collapse = ", "))
  res <- p$VALUE
  names(res) <- p$PARAMETER
  attr(res, "file") <- normalizePath(path)
  res
}

# Returns the text value of a parameter; "" when absent and not required.
hl_get <- function(params, name, required = TRUE, default = "") {
  if (!(name %in% names(params)) || params[[name]] == "") {
    if (required && default == "") {
      stop("Missing parameter '", name, "' in ", attr(params, "file"))
    }
    return(default)
  }
  params[[name]]
}

# Same rule as autofill_input_choice for checkboxes: "T"/"TRUE" -> TRUE.
hl_get_bool <- function(params, name, default = FALSE) {
  v <- hl_get(params, name, required = FALSE, default = "")
  if (v == "") return(default)
  if (!(toupper(v) %in% c("T", "TRUE", "F", "FALSE"))) {
    stop("Parameter '", name, "' must be TRUE or FALSE, got '", v, "'")
  }
  toupper(v) %in% c("T", "TRUE")
}

# Numeric parameters: checked before the run (the scripts convert them with
# as.double / as.integer as server.R did, which would silently give NA).
hl_check_numbers <- function(params, names) {
  for (n in names) {
    v <- hl_get(params, n, required = FALSE)
    if (v != "" && is.na(suppressWarnings(as.numeric(v)))) {
      stop("Parameter '", n, "' must be a number, got '", v, "'")
    }
  }
  invisible(TRUE)
}

hl_check_choice <- function(value, name, choices) {
  if (!(value %in% choices)) {
    stop("Parameter '", name, "' must be one of: ", paste(choices, collapse = " | "), " (got '", value, "')")
  }
  value
}

hl_check_dir <- function(path, name) {
  if (!dir.exists(path)) stop("Folder of parameter '", name, "' not found: ", path)
  invisible(path)
}

hl_check_file <- function(path, name) {
  if (!file.exists(path) || dir.exists(path)) stop("File of parameter '", name, "' not found: ", path)
  invisible(path)
}

#----------------------------------------------------------- output folder ----
# house_button: creates <output_root>/<dd-mm-yy_HH-MM-SS>.
# Safety: the calculation scripts delete sub-folders of global_output
# (unlink(..., recursive=TRUE)). The folder is therefore always a NEW folder,
# strictly inside output_root, and must neither contain nor be contained in any
# input folder.
hl_create_output <- function(output_root, input_paths) {
  if (!dir.exists(output_root)) stop("Output folder not found: ", output_root)
  root <- normalizePath(output_root, winslash = "/", mustWork = TRUE)
  root <- sub("/+$", "", root)

  UUID_output <- format(Sys.time(), "%d-%m-%y_%H-%M-%S")
  out <- paste(root, UUID_output, sep = "/")
  while (file.exists(out)) {            # two runs launched in the same second
    Sys.sleep(1)
    UUID_output <- format(Sys.time(), "%d-%m-%y_%H-%M-%S")
    out <- paste(root, UUID_output, sep = "/")
  }

  is_inside <- function(a, b) {         # TRUE if a == b or a is inside b
    a <- paste0(sub("/+$", "", a), "/")
    b <- paste0(sub("/+$", "", b), "/")
    startsWith(a, b)
  }
  for (p in input_paths) {
    if (is.null(p) || length(p) == 0 || p == "") next
    if (!file.exists(p)) next
    np <- normalizePath(p, winslash = "/", mustWork = TRUE)
    if (is_inside(out, np) || is_inside(np, out)) {
      stop("Output folder ", out, " overlaps with input ", np, ". Choose an output folder outside the inputs.")
    }
  }

  if (!dir.create(out, showWarnings = FALSE)) stop("Cannot create output folder ", out)
  list(UUID_output = UUID_output, global_output = out)
}

#------------------------------------------------------------------ logging ---
# Console and log file:
#   - the log file (headless_<run>_log.txt in the run folder) receives
#     everything: the runner messages and all the output of the model scripts;
#   - the console only shows the runner messages (hl_step), the warnings of the
#     runner and the errors.
# The model scripts print with print()/cat() (standard output): sink() sends it
# to the log only. The runner messages are written to the log with cat() and to
# the console with message() (standard error, not sunk).
# The model scripts also send a few messages (dplyr "summarise()" notes):
# hl_source() runs a script and writes its messages to the log.
# Note: the parallel workers of the ELT write directly to the terminal
# (makeCluster(outfile = "") in elt/2 - vulnerability_property.R); their lines
# appear in the console, not in the log.
hl_log <- NULL   # list(con, file, t0) while a log is open

hl_now <- function() format(Sys.time(), "%H:%M:%S")

# Runner message: console + log.
hl_step <- function(...) {
  txt <- paste0("[", hl_now(), "] ", paste0(..., collapse = ""))
  message(txt)
  if (!is.null(hl_log)) cat("\n", txt, "\n", sep = "")
  invisible(txt)
}

# Runner warning: console + log.
hl_warn <- function(...) {
  txt <- paste0("WARNING: ", paste0(..., collapse = ""))
  message(txt)
  if (!is.null(hl_log)) cat("\n", txt, "\n", sep = "")
  invisible(txt)
}

# source() of a model script, its messages written to the log (not the console).
hl_source <- function(file) {
  withCallingHandlers(source(file),
                      message = function(m) {
                        cat(conditionMessage(m))
                        invokeRestart("muffleMessage")
                      })
}

hl_format_duration <- function(secs) {
  if (secs < 60) return(paste(round(secs, 1), "s"))
  if (secs < 3600) return(paste(round(secs / 60, 1), "min"))
  paste(round(secs / 3600, 2), "h")
}

hl_start_log <- function(global_output, run_name, t0 = Sys.time()) {
  log_file <- paste0(global_output, "/headless_", run_name, "_log.txt")
  con <- file(log_file, open = "wt")
  sink(con)
  hl_log <<- list(con = con, file = log_file, t0 = t0)
  cat("Run      :", run_name, "\n")
  cat("Started  :", format(t0), "\n")
  cat("R        :", R.version.string, "\n")
  cat("Output   :", global_output, "\n")
  if (length(hl_load_warnings) > 0) {
    cat("\nWarnings while loading the packages:\n")
    cat(paste0("  ", hl_load_warnings), sep = "\n")
  }
  message("Output : ", global_output)
  message("Log    : ", log_file)
  invisible(con)
}

hl_stop_log <- function() {
  secs <- as.numeric(Sys.time()) - as.numeric(hl_log$t0)
  cat("\nFinished :", format(Sys.time()), "\n")
  cat("Run time :", hl_format_duration(secs), "\n")
  sink()
  close(hl_log$con)
  message("[", hl_now(), "] Done in ", hl_format_duration(secs), ".")
  hl_log <<- NULL
}

#------------------------------------------------------- runner state ---------
# yelt/3 - report_downsizing.R ends with rm(list=ls(all=TRUE)) (id_run
# "Central"), which empties the global environment. In Shiny this only removed
# the globals: the server function's own objects survived. Here the runner's
# objects (hl_* and the given extra names) are moved from the global
# environment to an environment attached to the search path, where the wipe
# does not reach them. They are moved, not copied, so there is only one binding:
# reads and <<- from global functions still find it through the search path.
# Do not assign a moved name again with <- at top level (it would create a
# global copy that hides it).
hl_persist <- function(extra = character(0)) {
  if (!"headless_runner" %in% search()) attach(NULL, name = "headless_runner", warn.conflicts = FALSE)
  keep <- as.environment("headless_runner")
  g <- globalenv()
  nm <- unique(c(grep("^hl_", ls(g, all.names = TRUE), value = TRUE), extra))
  for (n in nm[vapply(nm, exists, logical(1), envir = g, inherits = FALSE)]) {
    assign(n, get(n, envir = g), envir = keep)
    rm(list = n, envir = g)
  }
  invisible(nm)
}

# Copy of the parameter file in the run folder.
hl_copy_params <- function(params, global_output) {
  invisible(file.copy(attr(params, "file"), paste0(global_output, "/headless_parameters_", basename(attr(params, "file")))))
}

#------------------------------------------------------------ start_launch ----
# Mirrors observeEvent(input$start_launch) of server.R for a non-AoC run.
# Import / ELT / YELT / data_visu are the step check boxes of the start tab.
hl_start_launch <- function(app_dir, global_output, entity_name, peril_choice, local_currency,
                            Import, ELT, YELT, data_visu, Notus_Cube) {
  app_dir       <<- app_dir
  global_output <<- global_output

  # runApp() runs the app from its folder (server.R: app_dir <<- getwd()) and
  # some scripts use paths relative to it (e.g. "www/WEIGHTS_DISTRIBUTION.xlsx").
  setwd(app_dir)

  hl_source(paste0(app_dir, "/start/0 - inialization_variable.R"))
  hl_source(paste0(app_dir, "/start/0 - functions_load_gross_clymene_exposure.R"))

  AOC   <<- "No"
  ELT1x <<- "No"

  Import      <<- Import
  ELT         <<- ELT
  YELT        <<- YELT
  entity_name <<- entity_name
  peril_type  <<- peril_choice
  data_visu   <<- data_visu

  if (peril_type == "Terrorism") {
    peril_type <<- "TE"
  } else {
    peril_type <<- "CF"
  }

  local_currency <<- local_currency

  Conflagration_peril <<- 1

  # 0 --> Import, -1 --> ELT, -2 --> YELT
  expo_pretreatment <<- ifelse(Import, 0, ifelse(ELT, -1, -2))

  Clymene_referential <<- ""
  if (Clymene_referential == "") {
    Clymene_referential  <<- paste0(app_dir, "/www/CLYMENE_REFERENCE_TABLES.xlsx")
    internal_referential <<- "Internal referential"
  }

  # input$file_Notus_Cube$datapath is NULL when no file is given
  Notus_Cube <<- Notus_Cube

  Conflagration_mode <<- (peril_type == "CF")

  if (!(exists("Input_parameters"))) {
    Input_parameters <<- list(PARAMETER = c("Entity name", "Peril", "Catfile size", "Currency", "Exposure mode", "Clymene referential", "Conflagration peril",
                                            "Property structure total DR threshold", "Square map resolution", "Industrial site surface", "Industrial site resolution",
                                            "Number of threads", "Job size", "ELT tonnage resolution", "Lower hazard severity threshold", "PGF", "PEA", "DQR", "Total adjustment",
                                            "YELT full size", "Enable weights", "Loss materiality threshold", "Run supplementation", "Correlation between miss factors", "Number of YELT programs",
                                            "YELT interpolation type", "Correlation between property and non-property for supplementation", "Input format supplementation"),
                              VALUE = c(entity_name, peril_type, catfile_target_size, local_currency, expo_pretreatment, internal_referential, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""))
  }
  invisible(NULL)
}

# Common parameters of every run.
hl_common_params <- function(params) {
  list(
    output_root    = hl_get(params, "output_folder"),
    entity_name    = hl_get(params, "entity_name", required = FALSE, default = "AXA"),
    peril_choice   = hl_check_choice(hl_get(params, "peril"), "peril", c("Terrorism", "Conflagration")),
    local_currency = hl_get(params, "currency", required = FALSE, default = "EUR")
  )
}

#----------------------------------------------------------- error report ----
# On error: R has already printed the error message in the console. The
# handler writes the message and the last calls (where it happened) to the log,
# closes it and quits with status 1.
options(error = function() {
  if (!is.null(hl_log)) {
    calls <- sys.calls()
    txt <- vapply(calls, function(cl) paste(deparse(cl, nlines = 1L, width.cutoff = 150L), collapse = ""), "")
    txt <- txt[!grepl("^(local|eval|withVisible|source|function|withCallingHandlers|doTryCatch|tryCatch)", txt)]
    cat("\nERROR:", geterrmessage())
    cat("Call stack (most recent last):\n")
    cat(paste0("  ", utils::tail(txt, 12)), sep = "\n")
    while (sink.number() > 0) sink()
    close(hl_log$con)
    message("[", hl_now(), "] Stopped with an error. Details in the log: ", hl_log$file)
  }
  # developer option: HL_DEBUG_DUMP=<file> saves all frames for debugger()
  if (Sys.getenv("HL_DEBUG_DUMP") != "") {
    dump.frames("hl_dump", to.file = FALSE)
    save(hl_dump, file = Sys.getenv("HL_DEBUG_DUMP"))
  }
  if (!interactive()) quit(save = "no", status = 1)
})
