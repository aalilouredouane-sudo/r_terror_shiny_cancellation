# Builds a FAKE Notus exposure cube for the Terrorism import test.
#
# Usage: R -f make_notus_cube_fake.R --args <Model_inputs_ready.RData of a default import> <cube.csv>
#
# Format read by icd/1 - load_exposure_data_1.R (no real sample available):
#   SiteId, Coverage (B / C / I), GulExposure, NetExposure; one row per site and coverage.
# GulExposure = BValue / CValue / IValue of the site (0 when empty).
# NetExposure = NIV computed by the tool (default import), split by coverage in
# proportion to GulExposure. So the import with the cube should give the same TIV and
# NIV as the import without it.
library(data.table)
a <- commandArgs(TRUE)
e <- new.env(); load(a[1], envir = e)
s <- e$PTF$SITE[, .(SiteId = as.character(Id), B = BValue, C = CValue, I = IValue, NIV)]
for (v in c("B", "C", "I")) set(s, which(is.na(s[[v]])), v, 0)
cube <- melt(s, id.vars = c("SiteId", "NIV"), measure.vars = c("B", "C", "I"),
             variable.name = "Coverage", value.name = "GulExposure")
cube[, TIV := sum(GulExposure), by = SiteId]
cube[, NetExposure := ifelse(TIV > 0, NIV * GulExposure / TIV, ifelse(Coverage == "B", NIV, 0))]
cube <- cube[order(SiteId, Coverage), .(SiteId, Coverage, GulExposure, NetExposure)]
fwrite(cube, a[2])
cat("sites:", uniqueN(cube$SiteId), " rows:", nrow(cube), " total Gul:", sum(cube$GulExposure), " total Net:", sum(cube$NetExposure), "\n")
