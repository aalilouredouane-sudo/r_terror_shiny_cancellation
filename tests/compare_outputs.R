#-------------------------------------------------------------------------------
# Compares two output folders file by file (Shiny reference vs headless run).
#
# Usage:
#   R -f tests/compare_outputs.R --args <reference_folder> <headless_folder> [report.csv]
#
# For every file of the reference folder, the file with the same relative path
# is looked for in the headless folder and compared:
#   - IDENTICAL : same bytes
#   - EQUAL     : different bytes, same content (csv/txt read as tables, RData
#                 objects, every sheet of xlsx files), compared with all.equal
#                 at tolerance 0
#   - DIFFERENT : content differs (details given)
#   - MISSING   : not found in the headless folder
#   - SKIPPED   : html maps / images (contain random ids or timestamps)
# Files only present in the headless folder are listed as EXTRA.
# Headless-only files (headless_*_log.txt, headless_parameters_*) are ignored.
#-------------------------------------------------------------------------------

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2) stop("Usage: R -f tests/compare_outputs.R --args <reference_folder> <headless_folder> [report.csv]")
ref <- normalizePath(args[1]); hl <- normalizePath(args[2])
report_file <- if (length(args) >= 3) args[3] else ""

suppressPackageStartupMessages({ library(data.table); library(openxlsx) })

list_rel <- function(root) {
  f <- list.files(root, recursive = TRUE, all.files = FALSE)
  f <- f[!grepl("_files/", f)]                       # htmlwidgets dependencies
  f[!grepl("^headless_", basename(f))]
}

same_bytes <- function(a, b) {
  if (file.size(a) != file.size(b)) return(FALSE)
  identical(readBin(a, "raw", file.size(a)), readBin(b, "raw", file.size(b)))
}

cmp_content <- function(a, b) {
  ext <- tolower(tools::file_ext(a))
  res <- tryCatch({
    if (ext %in% c("csv", "txt")) {
      x <- fread(a, colClasses = "character", header = FALSE, sep = "auto", fill = TRUE)
      y <- fread(b, colClasses = "character", header = FALSE, sep = "auto", fill = TRUE)
      all.equal(x, y, check.attributes = FALSE)
    } else if (ext == "rdata") {
      e1 <- new.env(); e2 <- new.env(); load(a, e1); load(b, e2)
      n1 <- sort(ls(e1, all.names = TRUE)); n2 <- sort(ls(e2, all.names = TRUE))
      if (!identical(n1, n2)) return(paste("objects differ:", paste(setdiff(union(n1, n2), intersect(n1, n2)), collapse = ",")))
      out <- unlist(lapply(n1, function(n) { r <- all.equal(get(n, e1), get(n, e2), tolerance = 0); if (isTRUE(r)) NULL else paste(n, ":", paste(head(r, 3), collapse = " | ")) }))
      if (length(out) == 0) TRUE else out
    } else if (ext == "xlsx") {
      s1 <- getSheetNames(a); s2 <- getSheetNames(b)
      if (!identical(s1, s2)) return(paste("sheets differ:", paste(s1, collapse = ","), "vs", paste(s2, collapse = ",")))
      out <- unlist(lapply(s1, function(s) {
        x <- read.xlsx(a, sheet = s, colNames = FALSE, skipEmptyRows = FALSE, skipEmptyCols = FALSE)
        y <- read.xlsx(b, sheet = s, colNames = FALSE, skipEmptyRows = FALSE, skipEmptyCols = FALSE)
        r <- all.equal(x, y, tolerance = 0, check.attributes = FALSE)
        if (isTRUE(r)) NULL else paste("sheet", s, ":", paste(head(r, 3), collapse = " | "))
      }))
      if (length(out) == 0) TRUE else out
    } else {
      "no content comparison for this file type"
    }
  }, error = function(e) paste("comparison error:", conditionMessage(e)))
  res
}

fr <- list_rel(ref); fh <- list_rel(hl)
rows <- list()
for (f in fr) {
  a <- file.path(ref, f); b <- file.path(hl, f)
  ext <- tolower(tools::file_ext(f))
  if (!file.exists(b)) { rows[[f]] <- c(f, "MISSING", ""); next }
  if (ext %in% c("html", "jpeg", "jpg", "png")) {
    rows[[f]] <- c(f, if (same_bytes(a, b)) "IDENTICAL" else "SKIPPED", ""); next
  }
  if (same_bytes(a, b)) { rows[[f]] <- c(f, "IDENTICAL", ""); next }
  r <- cmp_content(a, b)
  rows[[f]] <- if (isTRUE(r)) c(f, "EQUAL", "") else c(f, "DIFFERENT", paste(r, collapse = " || "))
}
for (f in setdiff(fh, fr)) rows[[f]] <- c(f, "EXTRA", "")

rep <- as.data.frame(do.call(rbind, rows), stringsAsFactors = FALSE)
colnames(rep) <- c("file", "status", "details")
rownames(rep) <- NULL
cat("\nReference:", ref, "\nHeadless :", hl, "\n\n")
print(table(rep$status))
cat("\n")
bad <- rep[!(rep$status %in% c("IDENTICAL", "EQUAL", "SKIPPED")), ]
if (nrow(bad) > 0) { print(bad, right = FALSE) } else cat("All compared files are identical or equal.\n")
if (report_file != "") write.csv(rep, report_file, row.names = FALSE)
