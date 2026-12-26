# Known issues of the TC tool

Bugs and limits found while removing the Shiny interface. They are **kept as they are** in
the headless version (same behaviour as the original tool), unless the "Headless" column
says otherwise. They are to be dealt with during the Python migration.

Sources: reading of the code, parity tests (`tests/evidence/README.md`) and the user guide
(FY26 R Shiny user guide).

## Import (step 1)

| ID | Issue | Effect | Found by | Headless |
|----|-------|--------|----------|----------|
| IMP-01 | `icd/1 - load_exposure_data_1.R` splits the sites into files of `site_file_split` rows. When the number of sites is an exact multiple of `site_file_split`, the last batch is `n+1:n`. | The last file holds one empty row and a copy of the last site. "Generate RData" stops with "Mapping uncomplete", in the default mode too. | test, both (1103 sites, split 1103) | kept |
| IMP-02 | "Mapping uncomplete" does not say which file, row or column is empty. | The user has to search the files by hand. | test, both | kept |
| IMP-03 | A site removed from the mapping files is dropped without warning (inner merge on `Id`). | Exposure lost (test: 1 site, NIV -111 000). | test, both | kept |
| IMP-04 | A site written twice in the mapping files is counted twice. | Exposure doubled (test: NIV +111 000). | test, both | kept |
| IMP-05 | SEGMENT: `_` and spaces removed; STEC_LOB: spaces replaced by `.`, without warning. The user guide asks the user to do it by hand, and asks to remove `_` from STEC_LOB, which the tool does not do (the default STEC_LOB keeps `_`, and works). | The keys of the ELT may differ from what the user typed, so `Harp_Clymene_Lob` in the YELT mapping must use the cleaned key (e.g. `TEC.77010`). | test, both | kept |
| IMP-06 | No check of STEC_LOB against the Clymene mapping at import. | A typo is only seen at the YELT step (see YELT-01), after the ELT (hours on a real entity). | code | kept |
| IMP-07 | The message prints `Mapping complete: FALSE` before the check, whatever the result (it prints `exposure_mapping_complete` instead of `exposure_mapping_read`). | Misleading log. | test | kept |
| IMP-08 | Shiny writes the mapping files into the **input** exposure folder, after deleting its `Segment_and_STEC_LoBs_mapping_r` subfolder. The tab shows the path `.../Segment_and_STEC_LoBs_mapping/` (without `_r`, with a double `/`). | Input folder changed; the path shown is not the folder to edit. | code | changed: files written to the run output |
| IMP-09 | The "Generate RData" observer is created inside the import observer. | A second import in the same session creates a second observer: "Generate RData" runs twice. | code | not applicable |
| IMP-10 | `load_mapped_data.R` reads the first mapping file with `integer64="character"` and the next ones with the global option. It works only because `start/0 - inialization_variable.R` sets `options(datatable.integer64="character")`. | Fragile: without the option, 2 files or more stop in `rbind` (seen in the headless pass 2 before its fix). | test | headless pass 2 restores the options |
| IMP-11 | The industrial import stops if no Seveso 2 site is above the extraction threshold (`site_list_df` never created). With fewer than 20 sites, the top 20 and quartile selection gives NA indexes. | Crash / NA. | test (first industrial subset) | kept |
| IMP-12 | Sites with an empty BusinessUnit get `NA` in the default STEC_LOB key (`...#NA#...`) but an empty field in the file. | The key differs depending on how the user builds it. | test | kept |
| IMP-13 | The mapping files list the sites of every LoB, including those the ELT leaves out (macro LoBs such as MOTOR, `elt/2 - vulnerability_property.R`). | The user maps sites that are never modelled. | test | kept |
| IMP-14 | Notus cube: no sample and no description of its format. The format is only known from the code (`SiteId`, `Coverage` = B / C / I, `GulExposure`, `NetExposure`, one row per site and coverage). | Tested with a FAKE cube; to check with a real one from AXA XL. | code | kept |
| IMP-15 | Notus cube: a site missing from the cube, or with a missing coverage row, is dropped (inner merge, and `summarise` returns no row with dplyr >= 1.0). | Exposure lost without warning. | test, both | kept |
| IMP-16 | Notus cube: a coverage row written twice makes several rows for the site, then the merge with the mapping files multiplies them (4 rows in the test). | Exposure counted several times, without warning. | test, both | kept |
| IMP-17 | Notus cube: the coverage extraction `GulExposure[Coverage=="B"]` depends on the dplyr version (dplyr 0.8 requires exactly one value per site, dplyr >= 1.0 accepts 0 or several). | Same cube, different behaviour depending on the installed dplyr. | code | kept |
| IMP-18 | Notus cube: sites of the cube that are not in the exposure are ignored, and the cube is not reconciled with the Clymene values (TIV, NIV are taken as they are). | No reconciliation report although the cube is meant for exposure reconciliation (user guide). | test, both | kept |

## ELT (step 2)

| ID | Issue | Effect | Found by | Headless |
|----|-------|--------|----------|----------|
| ELT-01 | Parallel ELT: once, industrial site 23 came out incomplete (15 rows instead of 420), with no error. Run again, it was identical to the reference. Lead: the merge of the temporary files `tmp_<area>_<TNT>_<j>.csv`. | Silent loss of ELT rows. | test | kept |
| ELT-02 | `elt/2 - advance_inputs.R` (gas leak): `Epicenter_impact<-5000` is a local assignment (`<-` instead of `<<-`). | The value is not used outside the script. | code | kept |
| ELT-03 | Run time: several hours on a real entity (user guide). | Main pain point of the tool. | user | kept |

## YELT (step 3)

| ID | Issue | Effect | Found by | Headless |
|----|-------|--------|----------|----------|
| YELT-01 | The YELT stops ("Some items of .SDcols are not column names") when the Clymene mapping lists a LoB missing from the catfile. Shiny swallows the error. | Crash, silent in Shiny. | test | kept |
| YELT-02 | The code received is the convergence-study version (10 seeds). The supplementation needs `yearly_sim_1`, only created without supplementation. | The supplementation always stops ("object 'yearly_sim_1' not found"). | test | seeds 1-9 commented out in the original code |
| YELT-03 | Convergence version: `get_YELT` appends the full-size KPI (10 rows) and overwrites the 99.5 scenario and the frequency correlation with each seed. | These outputs showed seed 9, not seed 0. | test | fixed by YELT-02 |
| YELT-04 | "Severity choice" tab: `update_tab_suppp` (server.R lines 2527-2528) copies the `r` and `p` columns of `lob_freq_info.csv`, which only exist for a negative binomial. | With a Poisson frequency, Shiny closes the session before the choice tab. | test | no display, no bug |
| YELT-05 | After `rm(list=ls(all=TRUE))` at the end of `report_downsizing.R`, `if(AOC == 'Yes')` stops ("object 'AOC' not found"). | The outputs are written, but the Shiny session closes without "YELT Done". | test | kept (after the outputs) |
| YELT-06 | Mixed supplementation (fitted + custom LoBs) is not handled: the custom LoB and the simulation start right after the first fitted LoB, without waiting for the choices. | Crash in `random_loss_generator.R` ("subscript out of bounds"). | test, user | kept |
| YELT-07 | With several RunIDs, after the last LoB of a RunID the next RunID is never fitted. | Supplementation incomplete with several RunIDs. | code | kept (warning) |
| YELT-08 | With 2 scenarios per LoB, Lognormale, Weibull and GPD all fit exactly (fitting error 0). | The choice table cannot rank the laws. A Decision Helper is planned for the Python version. | test | distributions given in a file |
| YELT-09 | The supplementation fit is degenerate when the scenario return periods are below 1/λ (λ estimated from the YELT). | Unusable fit, no warning. | test | kept |
| YELT-10 | AoC: an unknown value in `Input_supplementation_dist.csv` silently becomes Pareto Right Truncated. | Wrong law without warning. | code | not used (no AoC) |

## Visualisation

| ID | Issue | Effect | Found by | Headless |
|----|-------|--------|----------|----------|
| VIS-01 | The exposure map needs a grid of area points; an industrial area file holds a single point (min = max). | `rasterFromXYZ` stops ("missing value where TRUE/FALSE needed"). | test, both | kept |
| VIS-02 | The maps need `rgdal` (removed from CRAN in 2023) and `saveWidget` needs pandoc (shipped with RStudio, missing from the command line). | Install issues outside RStudio. | test | kept |

## Environment

| ID | Issue | Effect | Found by | Headless |
|----|-------|--------|----------|----------|
| ENV-01 | `DistributionS4` (internal package) is not available outside AXA. The headless fallback recodes the old interface (positional constructors, `get.parameter(freq)["lambda"]`, `get.name(x)` without type); the argument order is an assumption. | To check on the AXA PC. | code | fallback |
| ENV-02 | dplyr 0.8.5 `filter()` returns a data.frame from a data.table, which breaks the industrial import. Production must use dplyr >= 1.0. | Crash with old dplyr. | test | kept |
