# Known issues of the TC tool

Bugs and limits found while removing the Shiny interface. They are **kept as they are** in
the headless version (same behaviour as the original tool), unless the "Headless" column
says otherwise. They are to be dealt with during the Python migration.

Sources: reading of the code, parity tests (tag `headless-v1.0-evidence`: `tests/evidence/TEST_REPORT.md`, `tests/evidence/proofs/`, `tests/evidence/earlier/earlier_tests.md`) and the user guide
(FY26 R Shiny user guide).
`server.R` and `ui.R` refer to the original Shiny interface, kept in the tag `headless-v1.0-evidence`
(also in commit d910101).

## Model limits

| ID | Limit | Effect | Source | Next step |
|----|-------|--------|--------|-----------|
| MOD-01 | The XL losses go through the Notus cube because the tool cannot replicate all the XL financial conditions from the Clymene property data. | Two ways of computing net exposure: the tool's (Clymene financial terms) and Notus (XL). | user, 2026-12-26 | the user will try to get the Clymene note describing how to compute losses from property data; work on it after the migration |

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
| IMP-19 | Custom mapping files saved by Excel with French settings: the `;` separator, Windows line endings, Windows-1252 and UTF-8 with BOM are read correctly (`fread`), but Excel writes MULTISITE as `VRAI`/`FAUX`. The column becomes text and the ELT tests `MULTISITE==TRUE`. | Multisite sites silently treated as single sites (test: 37 multisite sites, 0 treated as such). Excel in another language (`WAHR`, `VERO`) should behave the same (not tested). | test IMP-20..22, both (tag `headless-v1.0-evidence`, `tests/evidence/proofs/IMP-22_multisite_count.txt`) | kept |
| IMP-20 | Clymene writes deductibles between -1 and 0 for a percentage of the loss (Clymene *Exposure Calculation Methodology* V1.7, Feb. 2024, step 3: the absolute value is the share of the loss kept by the insured; for the exposure, at 100 % destruction, it is converted to |f| x TIV, then capped at the TIV). Seen in the CHE extract, the only one available (other entities may write other values): BDeduct = -0.1 on 213,023 site constraint rows, CDeduct = -0.1 on 120,199, IDeduct = -0.1 on 4,151, Deduct = -0.1 or -0.03 on 7,558; none in the layer constraints. `get_NL2` (`start/0 - functions_vulnerability.R`) reads every deductible as an amount: `pmax(LOSS_FGU - Deductible, 0)` adds 0.1 to the loss instead of keeping 10 % of it. Same formula for the layer deductibles. | The percentage deductibles are ignored: the net loss and the NIV of these sites are overstated by the deductible (10 % of the loss, 3 % on site level), plus 0.1 per level. As R reads them, NIV = TIV + 0.1 (123 sites of the R test o-files, the NIV > TIV seen in phase 1 of the Python migration). | Python migration, phase 2 (2026-12-28); convention confirmed by the Clymene documentation | kept. Migration: reproduced as R with a warning on any deductible below 0, site and layer constraints, any entity. Fixed after the migration on a dedicated branch: |f| x loss of the coverage level when -1 <= f < 0; values below -1 reported as errors |
| IMP-21 | `get_NL2` does not use the minimum and maximum layer deductibles (`MinDeduct`, `MaxDeduct` and their Bc/B/C/I forms of `LAYER_CONSTRAINT`), although `CLYMENE_OFILE_REFERENCE.xlsx` reads them. The Clymene methodology (steps 13 and 18, appendix B) applies them: retained deductible between the minimum and the maximum, maximum forced to +inf when missing. | Net loss overstated when the minimum applies, understated when the maximum applies. Extent unknown: to measure on each entity. | Python migration, phase 2 (2026-12-28), against the Clymene documentation | kept. Migration: as R, with a warning when these columns hold values. Fixed after the migration on a dedicated branch |
| IMP-22 | `get_NL2` does not use the contract site constraints (`CONTRACT_SITE_CONSTRAINT`) nor the layer site constraints (`LAYER_SITE_CONSTRAINT`), read and filtered at import. The Clymene methodology applies them to groups of sites (steps 6 to 15) before the layer terms. | Deductibles and limits on groups of sites ignored: net loss overstated where such groups exist. | Python migration, phase 2 (2026-12-28), against the Clymene documentation | kept. Migration: as R, with a warning giving the number of rows. Fixed after the migration on a dedicated branch |
| IMP-23 | `restrict_exposure` (`start/0 - functions_vulnerability.R`, CONTRACT_SITE_CONSTRAINT block) filters on `PTF2$Contract$Id`: the table is `CONTRACT`, so `PTF2$Contract` is NULL and the filter keeps no row. | CONTRACT_SITE_CONSTRAINT always emptied after the restriction. No effect on the losses today since `get_NL2` does not use it (IMP-22), but it must be fixed together with IMP-22. | Python migration, phase 2 (2026-12-28) | kept. Migration: as R. Fixed with IMP-22 |
| IMP-24 | The split of Value / BcValue into B, C, I values (`icd/1 - load_exposure_data_1.R` lines 210-227) is hard coded per LobTypeId (8 to 14). A contract with another LoB, or without LoB, keeps Alpha = Beta = -1: BcValue = -Value, IValue = 2 x Value, then BValue = -BcValue, CValue = 2 x BcValue. The Clymene methodology (step 1, table 1) gives the coefficients per LoB only for the 7 LoBs; it says nothing of a LoB outside the table. | The values of such a site are split wrongly without message: one coverage negative, another one too high (the total stays). None in the CHE extract (the only one available). | Python migration, phase 2 (2026-12-28) | kept. Migration: as R, with the warning CHK-SITE-SPLIT. After the migration: coefficients read from the LOB sheet of the referentials, and a LoB without coefficient reported as an error |
| IMP-25 | `get_NL1` (`start/0 - functions_vulnerability.R`) codes the layer limits with `Coverage = c("Limit", "BLimit", "BcLimit", "CLimit", "ILimit")` and `CoverageCode = c(0,4,1,2,3)`: BLimit gets the code of B+C (4) and BcLimit the code of B (1). The site limits and all deductibles are coded right. | A layer BLimit caps Building and Contents together, a layer BcLimit caps Building alone: NIV understated where Contents exist under a BLimit. The CHE extract (the only one available) has a BLimit on 873,944 layers (Terrorism) and no BcLimit. | Python migration, phase 2 (2026-12-28) | kept. Migration: as R, warning CHK-NIV-LAYER-LIMIT. Fixed after the migration on a dedicated branch |
| IMP-26 | `get_NL2`: the site limit is merged on `SiteId` only, which brings its Coverage (0, or NA when the site has no site limit); the site deductible is then merged on `(SiteId, Coverage)`. A site without site limit never gets its site deductible `Deduct`. | Site deductible ignored: NIV overstated. CHE: 7,558 of the 7,559 site deductibles Deduct are on sites without site limit (Terrorism). | Python migration, phase 2 (2026-12-28) | kept. Migration: as R, warning CHK-NIV-SITE-DEDUCT. Fixed after the migration on a dedicated branch |
| IMP-27 | `get_NL2` gives the losses of a contract to its first layer only (`PTF3$LAYER[match(ContractId, PTF3$LAYER$ContractId)]$Id`). | The other layers of a contract (excess layers, several shares) are ignored: NIV wrong for contracts with several layers. None in the CHE extract. | Python migration, phase 2 (2026-12-28) | kept. Migration: as R, warning CHK-NIV-LAYERS. Fixed after the migration on a dedicated branch |
| IMP-28 | `get_NL2` merges the losses with the constraints, the facultatives and the layers without checking that the ids are unique: a site constraint or a layer constraint written twice (e.g. one row per peril id of the run, 12 and 1), a site or a layer id written twice, duplicate the loss rows, which are then summed. | Loss counted once per row: NIV overstated. None in the CHE extract. | Python migration, phase 2 (2026-12-28) | kept. Migration: as R, warning CHK-NIV-TWICE. Fixed after the migration on a dedicated branch |
| IMP-29 | Other differences between `get_NL2` and the Clymene *Exposure Calculation Methodology* (V1.7), to review after the migration: deductibles and limits given on All or B+C are applied to the summed loss instead of being split with alpha / beta (steps 3, 4); the facultatives use their Share as given instead of min(1, share / layer share), and the layer facultatives apply before the XS point and layer amount instead of after them (steps 5, 22); the layer limits apply before the XS point (step 19 then 20 in Clymene); the layer facultative cession is not floored (a negative NIV is possible). | Possible differences of TIV / NIV between Clymene and the tool, as seen by the entities. None of the facultative cases in the CHE extract (no facultative). | Python migration, phase 2 (2026-12-28), against the Clymene documentation | kept. Audit of the differences with Clymene after the migration |

## ELT (step 2)

| ID | Issue | Effect | Found by | Headless |
|----|-------|--------|----------|----------|
| ELT-01 | Parallel ELT: once, industrial site 23 came out incomplete (15 rows instead of 420), with no error. Run again, it was identical to the reference. Lead: the merge of the temporary files `tmp_<area>_<TNT>_<j>.csv`. | Silent loss of ELT rows. | test | kept |
| ELT-02 | `elt/2 - advance_inputs.R` (gas leak): `Epicenter_impact<-5000` is a local assignment (`<-` instead of `<<-`). | The value is not used outside the script. | code | kept |
| ELT-03 | Run time: several hours on a real entity (user guide). | Main pain point of the tool. | user | kept |
| ELT-04 | The resolution choice "Unknown" (ui.R `elt_number_tonnage`) is not handled by `elt/2 - advance_inputs.R`: `as.integer("Unknown")` is NA. | Stops at once ("'length.out' must be a non-negative number"). | test ELT-09, both | kept |
| ELT-05 | The temporary files are named `tmp_<area>_<TNT>_<job>.csv` and the area is read back as the 2nd part of the name split on `_` (`elt/2 - vulnerability_property.R`, after the parallel loop). An area whose name holds `_` (e.g. `Geneva_Centre.csv`) is read back as `Geneva`. | The ELT is saved under the wrong area name; for Terrorism the weights of the map are looked up under that name (`grid_sp[["Geneva"]]`). Not run; found while migrating the areas (2026-12-27). | code | kept |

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
| YELT-11 | Weighting 2 ("Update ELT weights"): `yelt_generation.R` forces the area columns to (numeric, numeric, numeric, character), i.e. expects `LON, LAT, WEIGHT, PROFILE`. The GRM area files are `lon, lat, PROFILE, WEIGHT`. | PROFILE becomes NA, WEIGHT stays text: stops on `N/WEIGHT` ("non-numeric argument"). | test, both | kept |
| YELT-12 | Weighting 2: `area_weights_methods` is only set for weighting 0 and 1, but `get_YELT` reads it in every mode. | Weighting 2 always stops ("object 'area_weights_methods' not found"), whatever the area format: the option is unusable in the code received. To check against the production code. | test, both | kept |
| YELT-13 | Weighting 2: the user guide names the profile "Highrisk", the Clymene referential (`YELT_AREA_PROFILE`) names it "High". A profile missing from the referential is forced to Neutral without warning. | A user following the guide loses the profile. | code (not testable, see YELT-12) | kept |
| YELT-14 | With the default referential, High has the same weight as Neutral (absolute 1); only its TNT floor differs (100 kg). The user guide says these points "have a higher probability to see an event". | Guide and default referential disagree. High is riskier in severity (bigger minimum TNT), not in frequency. | code, user 2026-12-26 | kept |
| YELT-15 | "x_log_linear" is the maximum of the linear and the log-linear interpolations (`yelt_functions.R`), not a log-linear interpolation as described; log(0) warnings are switched off and the NA set to 0. | Behaviour differs from its description. | code | kept |
| YELT-16 | A frequency file with a zero frequency is not checked. | Stops ("object 'Freq' not found"). | test YLT-07, both | kept |
| YELT-17 | The severity cap is not checked against the ELT: a cap above the largest TNT of the ELT, or a floor above the cap, gives NA TNT columns. | Stops ("column(s) not found: NA"), with no message on the cause. | test YLT-10, YLT-12, both | kept |
| YELT-18 | Every area of the allocation needs a frequency file and an ELT; the tool does not check it. | Stops ("argument is of length zero"). | test YLT-18, YLT-19, both | kept |
| YELT-19 | With weighting 1, an area name missing from the OSM weight referential is not reported. | Stops ("attempt to select less than one element in get1index"). | test YLT-20, both | kept |
| YELT-20 | The ELTs of all areas must have the same LoB columns (`rbind` without `fill`). A LoB present in one area only is not handled. | Stops ("Item 2 has 13 columns, inconsistent with item 1"). | test YLT-24, both | kept |
| YELT-21 | `catfile_target_size` is fixed at 50 000 (`start/0 - inialization_variable.R`) and the downsizing keeps one year every `yelt_trials / 50000`. `yelt_trials` must be a multiple of 50 000; this is neither checked nor written in the user guide. | Any other value stops at the downsizing ("invalid 'times' value"), after the whole simulation. | test YLT-34 (12 345), YLT-35 (1 000), both | kept |
| YELT-22 | Industrial YELT: the entity must rename the `SevXX` of the allocation (user, 2026-12-26). Not renamed, it is not checked. | Stops ("Non-numeric argument to mathematical function"). | test YLT-46, both | kept |
| YELT-23 | Supplementation: a property / non-property correlation of 1 is not checked. | Stops ("the correlation matrix is not positive semi definite"). | test SUP-09, both | kept |
| YELT-24 | Supplementation with custom LoBs: `LoB_step2` is incremented twice per LoB, at the end of `supplementation/3 - fit_custom.R` (`LoB_step2<<-LoB_step2+1`) and in the loop of `3 - aoc_supplementation.R`. Only custom LoBs 1, 3, 5... are loaded. | With 2 custom LoBs or more: stops in `random_loss_generator.R` ("length of 'dimnames' [2] not equal to array extent"). Only one custom LoB works. | test SUP-15, both (log: only Supp_Life loaded) | kept |
| YELT-25 | A LoB of the ELT missing from the Clymene mapping: the check of `report_downsizing_functions.R` (line 192) is wrapped in `try()`, so it only prints "LoB mapping is not valid, please contact GRM" and the run goes on. | Catfiles written without the losses of that LoB, run ends normally (test: -31 102 on the Property catfile). In Shiny the message is only in the R console. | test YLT-26, both (tag `headless-v1.0-evidence`, `tests/evidence/proofs/YLT-26_unmapped_lob.txt`) | kept |
| YELT-26 | `yelt/3 - retreatement_yelt_first.R` (lines 17-18) reads the entity, peril, currency and area from the ELT file name `MM_<entity>_<peril>_ELT_<currency>_<area>.csv` split on `_`, by position (parts 2, 3, 5, 6). An entity, a currency or an area whose name holds `_` shifts the parts: with the entity `AXA_GIE`, the area of `MM_AXA_GIE_TE_ELT_EUR_Geneva.csv` is read as `EUR` (checked with R 3.5.2 on these lines, 2026-12-27). | The ELTs no longer match the areas of the allocation: the YELT stops or uses the wrong ELT. Entities must not use `_` in the entity name, the currency or the area names. | code, R 3.5.2 on the lines | kept |

## Decisions for the Python migration

Taken with the user. The headless R version keeps the original behaviour; these apply to the
Python version or later.

| ID | Decision | Linked | When |
|----|----------|--------|------|
| DEC-01 | Remove weighting 2 ("Update ELT weights from profile"): unusable in the code received (YELT-11, YELT-12) and not used. | YELT-11..14 | post-migration |
| DEC-02 | If area profiles come back: the High floor becomes "TNT floor already given + 100 kg" instead of a fixed 100 kg. Document that High means riskier in severity, not in frequency. | YELT-14 | post-migration |
| DEC-03 | Keep only the linear interpolation in Python. Spline and x_log_linear are never used in production (the ELT is built with every wanted TNT); they stay in the headless R version. | YELT-15 | Python migration |
| DEC-04 | To discuss: compute the loss of the drawn TNT directly instead of building an ELT and interpolating in it. See "Topics to discuss" below. | ELT-03 | post-migration, to discuss |
| DEC-05 | During the migration, the number of simulated years must be a multiple of 50 000 (checked before the run in Python). After the migration, work on another downsizing method, as for the multiline tool. | YELT-21 | post-migration |

### Topics to discuss

**ELT run time (ELT-03) and direct loss computation (DEC-04).** Notes from reading
`elt/2 - vulnerability_property.R` and `stochLossCalculation` (`start/0 - functions_vulnerability.R`):

- The ELT costs (grid points x TNT values) loss computations. The YELT draws about
  (years x frequency) events. With 500 000 years: about 50 000 terrorism events (frequency
  ~0.1), but millions for gas leak (mean 4 per year). Direct computation saves work only when
  there are fewer events than grid points x TNT values, so mostly for terrorism. The ELT is
  also reused across YELT runs (seeds, supplementation, sensitivities) and by the visualisation.
- Direct computation removes the interpolation error (TE test: linear mean 263.0 vs spline 265.7).
- Likely hot spots, to confirm by profiling: for each grid point and each TNT, the sites in the
  bounding box are searched by a full scan of the portfolio (`PTF2$SITE[Latitude > ... ]`,
  i.e. grid points x TNT x sites comparisons); per-row `lapply`/`apply` on distances; one
  temporary CSV per batch, read back and merged, then the final `fwrite`. The CSV writes are
  probably not the main cost (data.table `fwrite`/`fread` are fast) but they are measured, not guessed.
- Leads: a spatial index (grid cells or k-d tree) to find the sites within the maximum radius;
  skip grid points with no site within the radius (loss 0); vectorise distance, overpressure
  and damage ratio over all (point, site) pairs; compute the losses in memory and write once;
  cache (point, TNT) losses if direct computation is chosen.
- First step: profile one real entity (time per block: site search, vulnerability, financial
  terms, I/O) before choosing.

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
