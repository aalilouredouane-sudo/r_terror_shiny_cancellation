# Earlier parity tests (before the test catalogue)

These tests were run one by one while the Shiny interface was removed, before the test
catalogue (`tests/catalogue.csv`). They are kept as history; every case is run again by the
catalogue, see `../TEST_REPORT.md`. The csv files of this folder are their comparison reports.

Reference = the original `server.R`, driven through `shiny::testServer` by
`tests/run_shiny_reference.R`. Headless = `run_import.R`, `run_elt.R`, `run_yelt.R`.
Both run on R 3.5.2 (the production version) with the same inputs and parameters.
Reports produced by `tests/compare_outputs.R`.

Status meanings:
- IDENTICAL: the bytes are the same.
- EQUAL: the content is the same (xlsx/RData that differ only by their timestamps).
- SKIPPED: html and images are not compared.
- EXTRA: the file is only in the headless output.

The headless import writes the mapping csv
(`Segment_and_STEC_LoBs_mapping_r/Full_exposed_sites_list_...csv`) to its output folder,
where Shiny writes it to the exposure folder. That is why each import has one EXTRA file. It
was compared separately with the file Shiny wrote: identical in every test.

In each YELT test, the reference and headless runs read the same ELT, so the test covers
the YELT step on its own.

## Test data

The inputs are described in `o_r_terrorism_shiny_deletion/inputs/README.md`: CHE exposure
subsets filtered from the real o-files, real area maps, and fake hazard files.

| | Terrorism | Conflagration gas leak | Conflagration industrial |
|---|---|---|---|
| Exposure | 3002 contracts, 3556 sites | 3176 contracts, 4600 sites | same as gas leak |
| Areas | Bern, Geneva, Zurich | Bern, Geneva, Zurich | 58 Seveso 2 sites extracted by the import (threshold 1e7) |
| YELT | 50 000 trials, weighting 1, linear | 50 000 trials, weighting 0, linear | 50 000 trials, weighting 0, linear |
| R packages | data.table 1.12.8, dplyr 1.0.0 (also run with dplyr 0.8.5) | data.table 1.12.8, dplyr 1.0.0 | data.table 1.12.8, dplyr 1.0.0 |

## Results

| ID | Objective | Expected | Result | Report |
|----|-----------|----------|--------|--------|
| PAR-TE-IMPORT-01 | Import, Terrorism, default mapping | same outputs | 1 identical, 2 equal, 2 skipped, 1 extra | `import_te_compare.csv` |
| PAR-TE-ELT-01 | ELT, Terrorism, 3 areas, 12 TNT | same outputs | 8/8 identical | `elt_te_compare.csv` |
| PAR-TE-YELT-01 | YELT, Terrorism: downsizing, catfiles of seeds 0-9, report | same outputs | 107 identical, 1 equal (xlsx report) | `yelt_te_compare.csv` |
| PAR-CFG-IMPORT-01 | Import, Conflagration gas leak | same outputs | 1 identical, 2 equal, 2 skipped, 1 extra | `import_cf_gas_compare.csv` |
| PAR-CFG-ELT-01 | ELT, gas leak, 3 areas, 12 TNT | same outputs | 8/8 identical | `elt_cf_gas_compare.csv` |
| PAR-CFG-YELT-01 | YELT, gas leak | same outputs | 104 identical, 1 equal (xlsx report) | `yelt_cf_gas_compare.csv` |
| PAR-CFI-IMPORT-01 | Import, Conflagration industrial, with extraction of the Seveso 2 sites | same outputs | 60 identical (including the 58 site areas and the allocation), 3 equal, 4 skipped, 1 extra | `import_cf_industrial_compare.csv` |
| PAR-CFI-ELT-01 | ELT, industrial, 58 sites | same outputs | 57/58 site ELTs identical; site 23 incomplete in the headless run (see below) | `elt_cf_industrial_compare.csv` |
| PAR-CFI-YELT-01 | YELT, industrial, Sev_type renamed from SevXX to Industrial | same outputs | 214 identical, 1 equal (xlsx report) | `yelt_cf_industrial_compare.csv` |

### PAR-CFI-ELT-01: site 23

- **Symptom.** In the headless run, `MM_CHE_CF_ELT_CHF_CHE-IndustrialSite23.csv` has 15 rows
  (TNT 3089 only). The reference has 420 rows (35 points x 12 TNT).
- **Not a migration difference.** Both runs source the same calculation scripts. Run again
  alone (same parameters, only site 23 in the area folder), the headless ELT of site 23 is
  identical, byte for byte, to the reference.
- **Behaviour of the original code.** The original parallel ELT
  (`elt/2 - vulnerability_property.R`: 7 jobs per site on 3 snow workers, temporary files
  merged afterwards) can, rarely, give an incomplete ELT without any error. The reference
  and headless ELTs were running at the same time on the machine.
- **Follow-up.** The cause is not identified. It is kept as it is (bugs are kept during the
  Shiny removal) and listed for after the migration. The industrial YELT test uses the
  complete ELT (the reference one) on both sides.

The first Terrorism run used dplyr 0.8.5, with the same results (`*_te_dplyr085_compare.csv`).
The local R 3.5.2 install was then given dplyr 1.0.0 in a separate library: the industrial
import needs `filter()` to keep the data.table class, so production must run dplyr >= 1.0.

## Import with a custom mapping (2 passes)

Pass 1 writes the site mapping files and stops; the user edits them; pass 2 builds the
RData. The edits follow the user guide (page 16), made by
`o_r_terrorism_shiny_deletion/scripts/make_custom_mapping_te.py`:
- SEGMENT stays Property;
- STEC_LOB = Entity#Network#BusinessUnit, `_` removed (e.g. `AXAVERSICHERUNGENAG#AGENT#BOX93000`);
- MULTISITE = TRUE for the 7 MOTOR_PER sites;
- edge case: a space in the STEC_LOB of the ENGINEERING sites (`TEC 77010`).

`site_file_split` = 500, so the 1103 sites are in 3 files. The reference script copies the
same edited files into the folder where Shiny wrote them, then clicks "Generate RData".

| ID | Objective | Expected | Result | Report |
|----|-----------|----------|--------|--------|
| PAR-TE-IMPORT-02 | Custom mapping, 3 edited files | same outputs | RData identical (the edited STEC_LOB and MULTISITE are in it, spaces turned into `.`), 2 xlsx equal, 2 html maps equal, 3 extra (headless copy of the mapping files) | `import_te_custom_compare.csv`, `import_te_custom_html_compare.csv` |
| E2E-TE-CUSTOM-01 | Headless chain on the custom RData: ELT (3 cities) then YELT with a Clymene mapping written for the new keys (`terrorism/mapping_custom`) | runs; same STEC LoB catfiles as the default mapping (same grouping of the sites) | ELT 11.8 min, columns = the custom keys; YELT "Cheers !!"; `no_segment` and `Property` catfiles identical to the default run | - |
| IMP-ERR-01 | One STEC_LOB left empty | same behaviour | both stop: "Mapping uncomplete" (no file or row given) | - |
| IMP-ERR-02 | One site removed from a file | same behaviour | both: 1102 sites, NIV 164 554 127 instead of 164 665 127, no warning | - |
| IMP-ERR-03 | One site written twice | same behaviour | both: 1104 sites for 1103 Ids, NIV 164 776 127, no warning | - |
| IMP-ERR-04 | Default mode, 1103 sites, `site_file_split` = 1103 | same behaviour | both stop: "Mapping uncomplete" (file 2 = 1 empty row + a copy of the last site) | - |

Not tested: the effect of MULTISITE = TRUE in the ELT. The test set it on the MOTOR_PER
sites, which the ELT leaves out anyway (macro LoB filter of `elt/2 - vulnerability_property.R`).

Fix in the headless runner: the first pass 2 stopped in `rbind` ("column 3 ... integer64").
R options are not saved in the pass-1 state file, so `datatable.integer64="character"`,
set by the tool in pass 1, was missing in pass 2. Pass 1 now saves the options set by the
tool and pass 2 restores them.

The issues seen here are listed in `KNOWN_ISSUES.md` (IMP-01 to IMP-12).

## Import with a Notus exposure cube

The cube (AXA XL only, user guide page 13) replaces the TIV / NIV computation of the
import (`icd/1 - load_exposure_data_1.R`, lines 269-290). No real cube was available: the
format is the one the code reads (`SiteId`, `Coverage` B / C / I, `GulExposure`,
`NetExposure`, one row per site and coverage). The FAKE cube
(`terrorism/notus_FAKE/Notus_cube_FAKE.csv`, made by `scripts/make_notus_cube_fake.R`)
holds, for the 1103 sites, the coverage values as GulExposure and the NIV computed by the
tool without cube, split by coverage, as NetExposure.

| ID | Objective | Expected | Result | Report |
|----|-----------|----------|--------|--------|
| PAR-TE-IMPORT-03 | Import with the Notus cube | same outputs | RData identical, 2 xlsx equal, 2 html maps equal, mapping file identical to the one Shiny wrote | `import_te_notus_compare.csv`, `import_te_notus_html_compare.csv` |
| NOTUS-01 | Cube built from the tool's own NIV vs import without cube | same TIV and NIV per site | 1103 sites in both; TIV equal, NIV equal within 5e-8; same columns, other order | - |
| NOTUS-ERR-01 | One site missing from the cube | same behaviour | both: the site is dropped (1102 sites, NIV 164 646 227), no warning | - |
| NOTUS-ERR-02 | One coverage row missing for a site | same behaviour | both: the whole site is dropped (1102 sites), no warning | - |
| NOTUS-ERR-03 | One coverage row written twice | same behaviour | both: the site is counted 4 times (1106 rows for 1103 Ids, NIV +56 700), no warning | - |
| NOTUS-ERR-04 | A site of the cube missing from the exposure | same behaviour | both: ignored (1103 sites, NIV unchanged) | - |

The issues are listed in `KNOWN_ISSUES.md` (IMP-14 to IMP-18).

## YELT options: weighting 2 and interpolations

Terrorism YELT on the existing ELT (same as PAR-TE-YELT-01), one option changed at a time.

| ID | Objective | Expected | Result | Report |
|----|-----------|----------|--------|--------|
| PAR-TE-YELT-02 | Interpolation x_log_linear | same outputs | 26 identical, 1 equal (xlsx) | `yelt_te_xlog_compare.csv` |
| PAR-TE-YELT-03 | Interpolation spline | same outputs | 26 identical, 1 equal (xlsx) | `yelt_te_spline_compare.csv` |
| WGT-01 | Weighting 2 ("Update ELT weights"), areas in the GRM format (`lon, lat, PROFILE, WEIGHT`), Geneva: 10 points High, 5 NoCloseSite (`terrorism/areas_profiles_FAKE`) | same behaviour | both stop: "non-numeric argument to binary operator" (`N/WEIGHT`) | - |
| WGT-02 | Same with the profile "Highrisk" (user guide name) | same behaviour | both stop, same error | - |
| WGT-03 | Weighting 2, columns in the order the code expects (`lon, lat, WEIGHT, PROFILE`, WEIGHT = 1) (`terrorism/areas_profiles_reordered_FAKE`) | same behaviour | both stop: "object 'area_weights_methods' not found" in `get_YELT` | - |
| WGT-04 | Same with "Highrisk" | same behaviour | both stop, same error | - |

Mean annual loss (full size): linear 263.0, spline 265.7 (+1.0%), x_log_linear 269.4
(+2.4%), the same order as the sensitivity study of the vulnerability documentation
(linear lowest, x log highest). Losses are small: fake hazard, small exposure.

Weighting 2 cannot run in the code received (KNOWN_ISSUES YELT-11, YELT-12), so the
profile names (YELT-13, YELT-14) could not be checked by a run.

Fix in the reference script: without supplementation, `report_downsizing.R` removes the
script's helpers (`rm(list=ls(all=TRUE))`), and the supplementation test placed after the
YELT click stopped with "could not find function gb" (after the outputs were written).
The parameter is now read before the click.

## Parameter templates

The templates of `templates/` list every parameter with its default value written out. They
were filled with the test values (paths, CHE, CHF, 50 000 trials, weighting 1) and run
headless. The reference is the earlier headless run with the short test file (defaults left
out), itself identical to Shiny.

| ID | Objective | Expected | Result |
|----|-----------|----------|--------|
| TPL-01 | The 4 templates are read by `hl_read_params` (comment lines, empty values) | no error | 13 / 14 / 25 / 12 parameters read (import / ELT / YELT / visualisation) |
| TPL-02 | Terrorism import from `parameters_import.csv` vs import run `25-12-26_15-47-13` | same outputs | 2 identical, 2 equal (xlsx), 2 html skipped |
| TPL-03 | Terrorism YELT from `parameters_yelt.csv` vs YELT run `25-12-26_19-30-54` | same outputs | 26 identical, 1 equal (xlsx) |

So the defaults written in the templates are the defaults of the runners.

## Data visualisation

`run_visualisation.R` against the original "Data visualisation" tab
(`tests/run_shiny_reference.R visualisation`). Same inputs as the ELT and YELT tests.
The maps are html widgets: `compare_outputs.R` skips them, so they were compared apart
(`*_html_compare.csv`, made by `tests/compare_html_widgets.py`). The random widget id (`htmlwidget-<20 hex>`) was replaced by a
fixed string and the rest compared byte by byte. Check of the method: two different maps
(Bern, Geneva) stay different after this step.

| ID | Objective | Expected | Result | Report |
|----|-----------|----------|--------|--------|
| PAR-TE-VIS-01 | Terrorism: exposure maps, TNT cost maps, weighted maps | same outputs | 7 identical; 36 html maps equal | `visu_te_compare.csv`, `visu_te_html_compare.csv` |
| PAR-CFG-VIS-01 | Gas leak: exposure maps, TNT cost maps | same outputs | 7 identical; 21 html maps equal | `visu_cf_gas_compare.csv`, `visu_cf_gas_html_compare.csv` |
| PAR-CFI-VIS-01 | Industrial: ELT cost maps (all sites, top 10) and summary table | same outputs | 59 identical; 12 html maps equal | `visu_cf_industrial_compare.csv`, `visu_cf_industrial_html_compare.csv` |
| PAR-CFI-VIS-02 | Industrial: exposure maps (`visu_cf_industrial_exposure.csv`) | same behaviour | both stop at the first site: "missing value where TRUE/FALSE needed" in `rasterFromXYZ` | - |

- PAR-CFI-VIS-02 is a limit of the original tool. An industrial area file holds a single
  point (min = max = the site coordinates), and the exposure map builds a raster grid
  from the area points, which needs at least two distinct points per axis.
- The maps need the package `rgdal` (used by `leaflet::addRasterImage` through
  `raster::projectRaster`). rgdal was removed from CRAN in 2023; version 1.4-8 was
  installed for these tests.

## Change to the original code: convergence seeds disabled

The code received is the version with the convergence study: the YELT is simulated with
10 seeds (0 to 9), and every downsizing output is written once per seed (`_1` to `_9`
suffixes). Production uses seed 0 only. The seeds 1 to 9 are now commented out (not
deleted) in `yelt/3 - yelt_generation.R` (9 lines) and `yelt/3 - report_downsizing.R`
(667 lines). Each line starts with `# [convergence study, unofficial seed disabled]`.
The two `rm(...)` calls that listed every seed are kept commented, and each is followed
by an `rm(...)` with the seed 0 names only. The AoC objects (`Input_parameters_1.1` to
`_7`) were not touched. The Shiny reference copy got the same change.

Why: with supplementation, `report_downsizing.R` reads `yearly_sim_1` to `_9`, which only
the run without supplementation creates. The supplementation runs stopped with
`object 'yearly_sim_1' not found`.

| ID | Objective | Expected | Result | Report |
|----|-----------|----------|--------|--------|
| SEED-TE-YELT-01 | YELT, Terrorism, after the change vs before | seed 0 outputs unchanged, seed 1-9 outputs gone | 23 identical, 1 equal (xlsx), 81 seed 1-9 files gone, 3 different (see below) | `yelt_te_seed0_compare.csv` |
| SUPP-TE-FIT-01 | Supplementation, 2 fitted LoBs (Weibull, Pareto Right Truncated) | run reaches the end | "Cheers !!", HEALTH and WC columns in the catfiles, Health and Casualty segments | - |
| SUPP-TE-CUSTOM-01 | Supplementation, 1 custom LoB | run reaches the end, same result when run again | "Cheers !!", LIFE column, Life segment; run again: 36 identical, 1 equal, timestamped file names only | `yelt_te_supp_custom_rerun_compare.csv` |

The 3 different files are written by `get_YELT` without a seed suffix
(`yelt/3 - yelt_functions.R`, lines 71 and 389-390):
- `..._YELT_PureProperty_full_size_simulated_KPI.csv` is appended by each seed: 10 rows
  before, 1 row now. The seed 0 row is unchanged.
- `..._99.5_Scenario_detail.csv` and `... - MM_Frequency_simulated_correlation.csv` were
  overwritten by each seed, so they showed seed 9. They now show seed 0.

### Supplementation: parity with the Shiny reference

The reference script fills the "Supplementation" tab and clicks its button. Then, each
time the "Severity choice" tab waits, it clicks with the distribution of the same file as
the headless run (`supplementation_distributions`, one row per fitted LoB, columns
`LoBName,Dist`).

| ID | Objective | Expected | Result | Report |
|----|-----------|----------|--------|--------|
| PAR-SUPP-FIT-01 | Supplementation, 2 fitted LoBs (Weibull, Pareto Right Truncated) | same outputs | 72 identical, 1 equal (xlsx report), 8 extra | `yelt_te_supp_fit_compare.csv` |
| PAR-SUPP-CUSTOM-01 | Supplementation, 1 custom LoB | same outputs | 36 identical, 1 equal (xlsx report); 2 different and 2 missing/extra pairs: timestamped file names only | `yelt_te_supp_custom_compare.csv` |

- The 8 extra files are the headless copies of the fit diagnostics of each LoB
  (`Supplementation_fit/<RunID>/<LoB>/`). Shiny overwrites these files for each LoB.
  The copies of the last LoB were checked: identical to the files Shiny left.
- Custom: the file `Custom Distribution-<date-time>.csv` has the time of the run in its
  name, and `Severity_Supp_Life.csv` gives its path. The two `Custom Distribution` files
  are identical.

### Supplementation: distribution file checks

The distribution of each fitted LoB is known in advance and given by the file
`supplementation_distributions` (decision of 2026-12-25: there is no choice step in the
headless run). The file is checked before the simulation; on error the run stops before
the output folder is created.

| ID | Objective | Expected | Result |
|----|-----------|----------|--------|
| SUPP-DIST-01 | Fitted LoBs, no distribution file (`yelt_te_supp_fit_nodist.csv`) | stops, names the fitted LoBs | stops: "The supplementation fits these LoBs: Supp_Health, Supp_WorkersComp. Give their severity distribution..." |
| SUPP-DIST-02 | One fitted LoB missing from the file | stops, names the LoB | stops: "No distribution given ... for the fitted LoB(s): Supp_WorkersComp" |
| SUPP-DIST-03 | Unknown distribution (`Gamma`) | stops, lists the allowed values | stops: "Unknown distribution(s) ...: Gamma. Allowed: Lognormale \| Weibull \| ..." |
| SUPP-DIST-04 | Custom LoB only, no distribution file | runs (no fitted LoB) | "Cheers !!" |

Two bugs of the original tool were found. Neither changes the results:
- **The "Severity choice" table crashes with a Poisson frequency.** `update_tab_suppp`
  (`server.R`, lines 2527-2528) copies the `r` and `p` columns of `lob_freq_info.csv`.
  These columns only exist for a negative binomial. With a Poisson the observer stops
  ("new columns would leave holes after existing columns"), and Shiny closes the session
  before the choice tab is shown. The fit is already done at that point. The reference
  script patches these two display lines in memory only, when the supplementation is on
  (`server.R` files are not changed). The headless runner has no display, so it does not
  have this bug.
- **The run ends with an error after the outputs are written.** `report_downsizing.R` ends
  with `rm(list=ls(all=TRUE))`, which also removes `AOC`. Then `if(AOC == 'Yes')` stops
  with `object 'AOC' not found`, in the supplementation button (custom) and in
  `supplementation_action` (fit). In Shiny the session closes, so the "YELT Done" message
  is never shown. All the outputs, "Cheers !!" included, are written before.

## Run times

The wall-clock times of these runs are **not reliable**. The test machine (a laptop on
battery) went to sleep or deep idle during most of the long runs: display off, then
"DarkWake to FullWake from Deep Idle" in the power log. The headless and reference ELTs did
not run under the same conditions, so their times can't be compared.

Check: the reference Terrorism ELT for Geneva alone, machine awake, takes 1.27 min. The
headless one takes 1.28 min, and the same area took 33 min inside a reference run made
during deep idle. There is no measurable run-time difference between Shiny and the
headless runner.

Measured machine awake (headless, reduced exposure, so not representative of a real
entity): ELT Terrorism, 3 areas, 10.3 min; YELT, any peril, 20-30 s. Future runs will
be launched with `caffeinate -i`.
