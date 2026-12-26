# Test report - command line TC tool vs original Shiny tool

Generated on 2026-12-26 by `tests/build_report.py` from 4 campaign(s): `night_20261226`, `elt09_20261226`, `elt20_20261226`, `final_20261226`.

## What is proven

Each **parity** case runs the same parameter file through the command line runner and through the original Shiny server (`tests/run_shiny_reference.R`, which clicks the Shiny buttons with `shiny::testServer`). A case passes when both runs end the same way (success, or the same error message) and every output file is identical (same bytes) or equal (same content: csv and xlsx cells, RData objects, html maps after removing their random id). Images and the run-time-stamped supplementation file are not compared byte for byte.

The **command line only** cases check what Shiny did not have: the parameter file checks (a wrong parameter stops the run before anything is written) and the custom mapping pass 1.

Every case has an objective, a source (code, user guide or known issue) and an expected result written before the run (`tests/cases.py`). When a case revealed a stop that both tools share, its expected result was then set to that stop and the issue added to `KNOWN_ISSUES.md` (the case cites its ID). The inputs are FAKE except the Clymene o-files (filtered real lines); see `o_r_terrorism_shiny_deletion/inputs/README.md` and `tests/generators/make_case_inputs.py`.

Some known issues needed a measure beyond the file comparison (how much is lost, how many sites are affected). These measures, with the script that gives them, are in `proofs/`.

## Summary

| Cases in the catalogue | Run | PASS | FAIL | Not run |
|---|---|---|---|---|
| 145 | 145 | 145 | 0 | 0 |

| Group | Cases | PASS | FAIL | Not run |
|---|---|---|---|---|
| Step 1 - Import | 22 | 22 | 0 | 0 |
| Step 2 - ELT | 20 | 20 | 0 | 0 |
| Step 3 - YELT | 46 | 46 | 0 | 0 |
| Step 3 - Supplementation | 26 | 26 | 0 | 0 |
| Data visualisation | 9 | 9 | 0 | 0 |
| Parameter checks (command line only) | 18 | 18 | 0 | 0 |
| Parameter templates | 4 | 4 | 0 | 0 |

Files compared in the parity cases: 3290 identical, 96 equal, 189 images not compared; html maps: 0 identical, 189 equal.

## Cases

Columns: **Expected** is the expected result (see above); **Result** is what the run gave; **Evidence** gives the counts of the file comparison (`cases/<ID>_files.csv`).

### Step 1 - Import

| ID | Case | Objective | Source | Expected | Mode | Verdict | Result | Evidence |
|---|---|---|---|---|---|---|---|---|
| IMP-01 | Terrorism import, default mapping | Default one-pass import of the TE exposure | server.R icd_button + load_mapped_data_button | same RData and reports as Shiny | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-02 | Gas leak import, default mapping | Default import for the gas leak peril | server.R icd_button | same RData and reports as Shiny | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-03 | Industrial import, default mapping | Default import for industrial site failure: Seveso 2 sites extracted as areas | server.R icd_button | same RData, same Industrial_sites_areas (58 sites) | command line vs Shiny | PASS | both succeed | 60 identical, 3 equal, 4 images; html 0 identical, 4 equal |
| IMP-04 | Notus cube | Net exposure of the XL sites read from a Notus cube | icd/1 - load_exposure_data_1.R; KNOWN_ISSUES MOD-01 | same RData as Shiny | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-05 | Notus cube with half of the sites | Sites missing from the cube | KNOWN_ISSUES IMP-15 | same RData as Shiny (missing sites dropped without warning) | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-06 | Notus cube with zero net exposure | Net exposure 0 for every site | icd/1 - load_exposure_data_1.R | same RData as Shiny | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-07 | Clymene peril iso2 forced | Terrorism exposure read with the conflagration Clymene peril code | ui.R icd_iso2_clymene | same behaviour as Shiny | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-08 | Mapping files split in several files | site_file_split smaller than the number of sites (3 files) | icd/1 - load_exposure_data_1.R | same RData as Shiny | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-09 | Number of sites an exact multiple of site_file_split | Known bug: last file with an empty row | KNOWN_ISSUES IMP-01 | both stop with 'Mapping uncomplete' | command line vs Shiny | PASS | both stop: 'Mapping uncomplete' | 0 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-10 | No Seveso 2 site above the threshold | Industrial import when no site is extracted | KNOWN_ISSUES IMP-11 | both stop ('site_list_df' not found, KNOWN_ISSUES IMP-11) | command line vs Shiny | PASS | both stop: 'object 'site_list_df' not found' | 0 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-11 | Low extraction threshold | More industrial sites extracted (threshold 1e6) | icd/1 - load_exposure_data_1.R | same RData and areas as Shiny | command line vs Shiny | PASS | both succeed | 174 identical, 3 equal, 4 images; html 0 identical, 4 equal |
| IMP-12 | Custom mapping, pass 1 | Pass 1 writes the mapping files and stops | run_import.R (no Shiny equivalent: Shiny waits for a click) | mapping files written, pass-1 state saved, next steps shown | command line only, must succeed | PASS | succeeds ('pass 1 done' shown) |  |
| IMP-13 | Custom mapping, pass 2 | RData built from edited mapping files | server.R load_mapped_data_button after editing | same RData as Shiny with the same edited files | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-14 | Custom mapping: new segment | 50 sites moved to the segment 'Commercial' | icd/1 - load_mapped_data.R | same RData as Shiny | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-15 | Custom mapping: multisite | 30 sites flagged MULTISITE = TRUE | icd/1 - load_mapped_data.R | same RData as Shiny | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-16 | Custom mapping: spaces and underscores | SEGMENT and STEC_LOB cleaned by the tool | KNOWN_ISSUES IMP-05 | same RData as Shiny | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-17 | Custom mapping: empty STEC_LOB | One empty STEC_LOB cell | KNOWN_ISSUES IMP-02 | both stop with 'Mapping uncomplete' | command line vs Shiny | PASS | both stop: 'Mapping uncomplete' | 0 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-18 | Custom mapping: site removed | One site removed from the mapping files | KNOWN_ISSUES IMP-03 | same RData as Shiny (site dropped without warning) | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-19 | Custom mapping: site duplicated | One site written twice | KNOWN_ISSUES IMP-04 | same RData as Shiny (site counted twice) | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-20 | Custom mapping saved by Excel (French) | Mapping files saved as 'CSV (point-virgule)': ';', Windows line endings, Windows-1252, VRAI/FAUX | icd/1 - load_mapped_data.R (fread); entities edit the files in Excel on Windows | same behaviour as Shiny | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-21 | Custom mapping saved by Excel (French, CSV UTF-8) | Same as IMP-20 with UTF-8 and a byte order mark | icd/1 - load_mapped_data.R (fread); entities edit the files in Excel on Windows | same behaviour as Shiny | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| IMP-22 | Multisite flags saved by Excel (French) | IMP-15 (30 multisite sites) saved by Excel: TRUE becomes VRAI | elt/2 - vulnerability_property.R (MULTISITE==TRUE) | same behaviour as Shiny; MULTISITE read as text, so no site is treated as multisite (KNOWN_ISSUES IMP-19) | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |

### Step 2 - ELT

| ID | Case | Objective | Source | Expected | Mode | Verdict | Result | Evidence |
|---|---|---|---|---|---|---|---|---|
| ELT-01 | Terrorism ELT, 3 areas | Base ELT (Bern, Geneva, Zurich, 12 TNT) | server.R elt_button | same ELTs as Shiny | command line vs Shiny | PASS | both succeed | 8 identical, 0 equal |
| ELT-02 | Gas leak ELT, 3 areas | Base gas leak ELT | server.R elt_button | same ELTs as Shiny | command line vs Shiny | PASS | both succeed | 8 identical, 0 equal |
| ELT-03 | Industrial ELT, 58 sites | Base industrial ELT | server.R elt_button | same ELTs as Shiny | command line vs Shiny | PASS | both succeed | 118 identical, 0 equal |
| ELT-04 | Tonnage resolution as FY20 | Number of TNT charges per point: as FY20 | ui.R elt_number_tonnage | same ELT as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-05 | Tonnage resolution 8 | Number of TNT charges per point: 8 | ui.R elt_number_tonnage | same ELT as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-06 | Tonnage resolution 25 | Number of TNT charges per point: 25 | ui.R elt_number_tonnage | same ELT as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-07 | Tonnage resolution 50 | Number of TNT charges per point: 50 | ui.R elt_number_tonnage | same ELT as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-08 | Tonnage resolution 100 | Number of TNT charges per point: 100 | ui.R elt_number_tonnage | same ELT as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-09 | Tonnage resolution Unknown | Number of TNT charges per point: Unknown | ui.R elt_number_tonnage | both stop ('length.out', KNOWN_ISSUES ELT-04) | command line vs Shiny | PASS | both stop: ''length.out' must be a non-negative number' | 3 identical, 0 equal |
| ELT-10 | DR threshold 0.5 | Total destruction from a damage ratio of 0.5 | ui.R elt_dr_treshold | same ELT as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-11 | DR threshold 1 | No forced total destruction | ui.R elt_dr_treshold | same ELT as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-12 | Area grid 100 m | Finer grid | ui.R elt_area_grid | same ELT as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-13 | Area grid 400 m | Coarser grid | ui.R elt_area_grid | same ELT as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-14 | One thread, small jobs | Parallel settings (1 core, 10 points per job) | ui.R elt_multithread, elt_eachthread | same ELT as Shiny (and as ELT-01 for Geneva) | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-15 | Area with a single point | Area file with one point | elt/2 - vulnerability_property.R | same behaviour as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-16 | Area without exposure | No site within the impact radius | elt/2 - vulnerability_property.R | same behaviour as Shiny (zero losses) | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-17 | Area profiles in the area file | Points with the profiles High and NoCloseSite | elt/2 - retreatement_elt_first.R | same ELT as Shiny (profiles copied in the ELT) | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-18 | Gas leak ELT, Geneva | Gas leak on one area | server.R elt_button | same ELT as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| ELT-19 | Industrial ELT, other site surface and grid | Site surface 100, grid 20, on 5 sites | ui.R elt_indus_surface, elt_indus_grid | same ELT as Shiny | command line vs Shiny | PASS | both succeed | 12 identical, 0 equal |
| ELT-20 | ELT from a custom mapping with a new segment | Exposure of IMP-14 (segment Commercial) | elt/2 - vulnerability_property.R | same ELT as Shiny, with Commercial loss columns | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |

### Step 3 - YELT

| ID | Case | Objective | Source | Expected | Mode | Verdict | Result | Evidence |
|---|---|---|---|---|---|---|---|---|
| YLT-01 | Terrorism YELT, predefined weights | Base TE YELT (weighting 1, linear) | server.R yelt_button | same catfiles and reports as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-02 | Equiprobable weights | weighting 0 | yelt/3 - yelt_generation.R | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 23 identical, 1 equal |
| YLT-03 | Spline interpolation | interpolation spline | yelt/3 - yelt_functions.R | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-04 | x_log_linear interpolation | interpolation x_log_linear | KNOWN_ISSUES YELT-15 | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-05 | Poisson frequency | mean = var (Poisson instead of negative binomial) | yelt/3 -load_hazard_generators.R | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-06 | High frequency | Mean 2 events a year | yelt/3 - yelt_functions.R | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-07 | Zero frequency | No event simulated | yelt/3 - yelt_functions.R | both stop ('Freq' not found, KNOWN_ISSUES YELT-16) | command line vs Shiny | PASS | both stop: 'object 'Freq' not found' | 24 identical, 0 equal |
| YLT-08 | Uniform severity only | Weight 1 on the uniform part | start/0 - inialization_variable.R r_sev | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-09 | GPD severity only | Weight 1 on the GPD part | start/0 - inialization_variable.R r_sev | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-10 | Severity cap above the ELT | TNT up to 100 000 kg, ELT up to 20 001 kg | yelt/3 - yelt_functions.R (interpolation outside the ELT) | both stop ('column(s) not found: NA', KNOWN_ISSUES YELT-17) | command line vs Shiny | PASS | both stop: 'column(s) not found: NA, NA, NA, NA, NA' | 21 identical, 0 equal |
| YLT-11 | Severity floor 100 kg | TNT drawn above 100 kg | ui.R yelt_severity_floor | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-12 | Severity floor above the cap | Floor 50 000 kg, cap 20 001 kg | yelt/3 - yelt_functions.R | both stop ('column(s) not found: NA', KNOWN_ISSUES YELT-17) | command line vs Shiny | PASS | both stop: 'column(s) not found: NA' | 13 identical, 0 equal |
| YLT-13 | Two RunIDs | Two allocation rows: two YELT programs | yelt/3 - yelt_generation.R | same outputs as Shiny (two catfile sets) | command line vs Shiny | PASS | both succeed | 38 identical, 2 equal |
| YLT-14 | Two macro zones | Geneva in a second frequency zone (FRA) | yelt/3 - yelt_functions.R | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 29 identical, 1 equal |
| YLT-15 | Two severity types | Geneva with its own severity | yelt/3 - yelt_functions.R | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 27 identical, 1 equal |
| YLT-16 | Area with a zero weight | Bern never hit | yelt/3 - yelt_generation.R | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-17 | Allocation weights below 1 | Weights summing to 0.6 | yelt/3 - yelt_generation.R | same behaviour as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-18 | Macro zone without frequency file | Zone XXX in the allocation | yelt/3 - yelt_functions.R | both stop ('argument is of length zero', KNOWN_ISSUES YELT-18) | command line vs Shiny | PASS | both stop: 'argument is of length zero' | 16 identical, 0 equal |
| YLT-19 | Area without ELT | Lausanne in the allocation, no ELT | yelt/3 - yelt_functions.R | both stop ('argument is of length zero', KNOWN_ISSUES YELT-18) | command line vs Shiny | PASS | both stop: 'argument is of length zero' | 13 identical, 0 equal |
| YLT-20 | Area name not in the OSM referential | Geneva renamed AreaOne, weighting 1 | yelt/3 - yelt_generation.R (cities_referential) | both stop ('get1index', KNOWN_ISSUES YELT-19) | command line vs Shiny | PASS | both stop: 'attempt to select less than one element in get1index' | 9 identical, 0 equal |
| YLT-21 | High profile in the ELT | 10 Geneva points High: TNT floor 100 kg with weighting 1 | KNOWN_ISSUES YELT-14, DEC-02 | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-22 | Custom weight referential | Airports weight 0.5 in Western Europe | ui.R yelt_weight_ref | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 27 identical, 1 equal |
| YLT-23 | Two segments | Engineering LoBs in their own segment | yelt/3 - report_downsizing.R | same outputs as Shiny (one catfile per segment) | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-24 | LoB missing from one ELT | One loss column missing in Bern | yelt/3 - retreatement_yelt_first.R | both stop ('inconsistent' columns, KNOWN_ISSUES YELT-20) | command line vs Shiny | PASS | both stop: 'Item 2 has 13 columns, inconsistent with item 1 which has 12 columns. To fill missing columns use fill=TRUE.' | 13 identical, 0 equal |
| YLT-25 | Mapping LoB not in the ELT | Extra row in the Clymene mapping | KNOWN_ISSUES YELT-01 | both stop ('.SDcols are not column names') | command line vs Shiny | PASS | both stop: 'Some items of .SDcols are not column names: [Property_AXA_VERSICHERUNGEN_AG#PROPERTY_COM#XX_00000#AGENT]' | 16 identical, 0 equal |
| YLT-26 | ELT LoB not mapped | A LoB of the ELT missing from the mapping | yelt/3 - report_downsizing.R | same outputs as Shiny: message 'LoB mapping is not valid' but the run goes on, LoB left out (KNOWN_ISSUES YELT-25) | command line vs Shiny | PASS | both stop: 'LoB mapping is not valid, please contact GRM for further information' | 26 identical, 1 equal |
| YLT-27 | Two keys mapped to one catfile LoB | GS mapped to US | yelt/3 - report_downsizing.R | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-28 | Adjustment factors | PGF 0.1, PEA 0.05, DQR 0.02 | ui.R yelt_pgf, yelt_pea, yelt_drq | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-29 | Materiality threshold 0 | Every loss kept | ui.R yelt_simulated_losses | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-30 | Very high materiality threshold | Every loss neglected (1e12) | ui.R yelt_simulated_losses | same behaviour as Shiny | command line vs Shiny | PASS | both succeed | 24 identical, 1 equal |
| YLT-31 | Miss factor correlation without supplementation | mf_correlation 0.5 | ui.R yelt_correl_miss_factors | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-32 | First event ID | start_event_id 1000 | ui.R event_id_start | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-33 | Full-size YELT saved | save_full_yelt TRUE | ui.R yelt_save_full | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 27 identical, 1 equal |
| YLT-34 | Number of years not round | 12 345 years | yelt/3 - report_downsizing.R | both stop ('invalid times value', KNOWN_ISSUES YELT-21) | command line vs Shiny | PASS | both stop: 'invalid 'times' value' | 19 identical, 0 equal |
| YLT-35 | Small number of years | 1 000 years | yelt/3 - report_downsizing.R | both stop ('invalid times value', KNOWN_ISSUES YELT-21) | command line vs Shiny | PASS | both stop: 'invalid 'times' value' | 19 identical, 0 equal |
| YLT-36 | Production number of years | 500 000 years (default) | ui.R yelt_number_trial | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-37 | Weighting 2, GRM column order | Update ELT weights from the area profiles | KNOWN_ISSUES YELT-11, YELT-12 | both stop (weighting 2 unusable) | command line vs Shiny | PASS | both stop: 'non-numeric argument to binary operator' | 9 identical, 0 equal |
| YLT-38 | Weighting 2, GRM order, profile Highrisk | Update ELT weights from the area profiles | KNOWN_ISSUES YELT-11, YELT-12 | both stop (weighting 2 unusable) | command line vs Shiny | PASS | both stop: 'non-numeric argument to binary operator' | 9 identical, 0 equal |
| YLT-39 | Weighting 2, column order expected by the code | Update ELT weights from the area profiles | KNOWN_ISSUES YELT-11, YELT-12 | both stop (weighting 2 unusable) | command line vs Shiny | PASS | both stop: 'object 'area_weights_methods' not found' | 10 identical, 0 equal |
| YLT-40 | Weighting 2, expected order, profile Highrisk | Update ELT weights from the area profiles | KNOWN_ISSUES YELT-11, YELT-12 | both stop (weighting 2 unusable) | command line vs Shiny | PASS | both stop: 'object 'area_weights_methods' not found' | 10 identical, 0 equal |
| YLT-41 | Gas leak YELT | Base gas leak YELT (weighting 0) | server.R yelt_button | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 23 identical, 1 equal |
| YLT-42 | Gas leak with weighting 1 | Predefined weights outside Terrorism | yelt/3 - yelt_generation.R | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 23 identical, 1 equal |
| YLT-43 | Gas leak with spline interpolation | interpolation spline | yelt/3 - yelt_functions.R | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 23 identical, 1 equal |
| YLT-44 | Gas leak with two macro zones | Identity frequency correlation of conflagration | yelt/3 - yelt_functions.R | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| YLT-45 | Industrial YELT | Base industrial YELT (SevXX renamed) | server.R yelt_button | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 133 identical, 1 equal |
| YLT-46 | Industrial YELT, SevXX not renamed | Allocation as written by the import | USER_GUIDE section 4 | both stop ('Non-numeric argument', KNOWN_ISSUES YELT-22) | command line vs Shiny | PASS | both stop: 'Non-numeric argument to mathematical function' | 120 identical, 0 equal |

### Step 3 - Supplementation

| ID | Case | Objective | Source | Expected | Mode | Verdict | Result | Evidence |
|---|---|---|---|---|---|---|---|---|
| SUP-01 | Fitted LoBs | 2 fitted LoBs, Weibull and Pareto RT | server.R suppf_button, suppp_button | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 72 identical, 1 equal |
| SUP-02 | Fitted LoBs, Lognormale | Both LoBs with the distribution Lognormale | ui.R suppp_distribution | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 72 identical, 1 equal |
| SUP-03 | Fitted LoBs, Generalized Pareto | Both LoBs with the distribution Generalized Pareto | ui.R suppp_distribution | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 72 identical, 1 equal |
| SUP-04 | Fitted LoBs, Weibull | Both LoBs with the distribution Weibull | ui.R suppp_distribution | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 72 identical, 1 equal |
| SUP-05 | Fitted LoBs, Pareto Right Truncated | Both LoBs with the distribution Pareto Right Truncated | ui.R suppp_distribution | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 72 identical, 1 equal |
| SUP-06 | French CSV format | Inputs with ';' and decimal ',' | ui.R suppf_format | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 72 identical, 1 equal |
| SUP-07 | German CSV format | Inputs with ';' and decimal '.' | ui.R suppf_format | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 72 identical, 1 equal |
| SUP-08 | Property / non-property correlation 0 | supplementation_correlation 0 | ui.R suppf_correlation | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 72 identical, 1 equal |
| SUP-09 | Property / non-property correlation 1 | supplementation_correlation 1 | ui.R suppf_correlation | both stop ('not positive semi definite', KNOWN_ISSUES YELT-23) | command line vs Shiny | PASS | both stop: '; error #1 ==> the correlation matrix is not positive semi definite i.e cannot be used as a correlation matrix ; error #2 ==> error from the correlation matrix: row 1 should equal row 3 as the lobs are assumed to be 100% correlated' | 54 identical, 0 equal |
| SUP-10 | No miss factor | Miss factors 0 | supplementation/3 - random_loss_generator.R | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 72 identical, 1 equal |
| SUP-11 | Miss factor correlation | mf_correlation 0.5 with supplementation | supplementation/3 - random_loss_generator.R | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 72 identical, 1 equal |
| SUP-12 | Scenario return periods below 1/lambda | RP 5 to 25 years | KNOWN_ISSUES YELT-09 | same behaviour as Shiny (degenerate fit) | command line vs Shiny | PASS | both succeed | 72 identical, 1 equal |
| SUP-13 | Supplementation with two RunIDs | Only the first RunID is fitted | KNOWN_ISSUES YELT-07 | same behaviour as Shiny; the command line warns that no catfile is written | command line vs Shiny | PASS | both succeed | 39 identical, 0 equal |
| SUP-14 | Custom LoB | 1 custom LoB (Supp_Life) | supplementation/3 - fit_custom.R | same outputs as Shiny (except the file named after the run time) | command line vs Shiny | PASS | both succeed; 4 file(s) differ only by the run time in their name or content (allowed) | 36 identical, 1 equal |
| SUP-15 | Two custom LoBs | Supp_Life and Supp_Accident, correlated | supplementation/3 - fit_custom.R | both stop ('dimnames', KNOWN_ISSUES YELT-24) | command line vs Shiny | PASS | both stop: 'length of 'dimnames' [2] not equal to array extent'; 4 file(s) differ only by the run time in their name or content (allowed) | 20 identical, 0 equal |
| SUP-16 | Fitted and custom LoBs mixed | Not handled by the tool | KNOWN_ISSUES YELT-06 | both stop ('subscript out of bounds') | command line vs Shiny | PASS | both stop: 'subscript out of bounds'; 4 file(s) differ only by the run time in their name or content (allowed) | 41 identical, 0 equal |
| SUP-17 | Distribution file with the Shiny labels | Dist given as '2/ NB - Weibull' | run_yelt.R hl_read_dist_choices | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 72 identical, 1 equal |
| SUP-18 | Distribution file with an extra LoB | A LoB that is not fitted | run_yelt.R | same outputs as Shiny; the command line warns that the LoB is ignored | command line vs Shiny | PASS | both succeed | 72 identical, 1 equal |
| SUP-19 | Distribution file: LoB given twice | Check of the distribution file | run_yelt.R | stops before the simulation, nothing written | command line only, must stop | PASS | stops: 'LoB(s) given more than once in /Users/waelaalilou/Documents/work/axa/o_r_terrorism_shiny_deletion/inputs/cases/supp_dist_errors/duplicated.csv: Supp_Health' |  |
| SUP-20 | Distribution file: unknown distribution | Check of the distribution file | run_yelt.R | stops before the simulation, nothing written | command line only, must stop | PASS | stops: 'Unknown distribution(s) in /Users/waelaalilou/Documents/work/axa/o_r_terrorism_shiny_deletion/inputs/cases/supp_dist_errors/unknown_law.csv: Gamma. Allowed: Lognormale | Weibull | Generalized Pareto | Pareto Right Truncated | 1/ NB - Lognormale | 2/ NB - Weibull | 3/ NB - Generalized Pareto | 4/ NB - Pareto Right Truncated' |  |
| SUP-21 | Distribution file: fitted LoB missing | Check of the distribution file | run_yelt.R | stops before the simulation, nothing written | command line only, must stop | PASS | stops: 'No distribution given in /Users/waelaalilou/Documents/work/axa/o_r_terrorism_shiny_deletion/inputs/cases/supp_dist_errors/missing_lob.csv for the fitted LoB(s): Supp_WorkersComp' |  |
| SUP-22 | Distribution file: wrong columns | Check of the distribution file | run_yelt.R | stops before the simulation, nothing written | command line only, must stop | PASS | stops: 'supplementation_distributions must have the columns LoBName and Dist: /Users/waelaalilou/Documents/work/axa/o_r_terrorism_shiny_deletion/inputs/cases/supp_dist_errors/wrong_columns.csv' |  |
| SUP-23 | No distribution file | Fitted LoBs without supplementation_distributions | run_yelt.R | stops before the simulation, nothing written | command line only, must stop | PASS | stops: 'The supplementation fits these LoBs: Supp_Health, Supp_WorkersComp. Give their severity distribution in a file (columns LoBName,Dist) with the parameter supplementation_distributions.' |  |
| SUP-24 | Fitted LoBs on a gas leak YELT | Supplementation of a conflagration YELT | supplementation/ (peril independent) | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 69 identical, 1 equal |
| SUP-25 | Fitted LoBs on an industrial YELT | Supplementation of a conflagration YELT | supplementation/ (peril independent) | same outputs as Shiny | command line vs Shiny | PASS | both succeed | 179 identical, 1 equal |
| SUP-26 | Custom LoB on a gas leak YELT | Supplementation of a conflagration YELT | supplementation/ (peril independent) | same outputs as Shiny | command line vs Shiny | PASS | both succeed; 4 file(s) differ only by the run time in their name or content (allowed) | 33 identical, 1 equal |

### Data visualisation

| ID | Case | Objective | Source | Expected | Mode | Verdict | Result | Evidence |
|---|---|---|---|---|---|---|---|---|
| VIS-01 | All Terrorism maps | Exposure, ELT and weighted maps | server.R data_visu_button | same maps as Shiny | command line vs Shiny | PASS | both succeed | 7 identical, 0 equal, 36 images; html 0 identical, 36 equal |
| VIS-02 | Exposure maps only | visualise_exposure only | server.R data_visu_button | same maps as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal, 3 images; html 0 identical, 3 equal |
| VIS-03 | ELT maps only | visualise_elt only | server.R data_visu_button | same maps as Shiny | command line vs Shiny | PASS | both succeed | 3 identical, 0 equal, 18 images; html 0 identical, 18 equal |
| VIS-04 | Weighted maps only | visualise_weighted_maps only | server.R data_visu_button | same maps as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal, 15 images; html 0 identical, 15 equal |
| VIS-05 | Weighted maps, custom referential | Weight referential given | ui.R visu_weight_ref | same maps as Shiny | command line vs Shiny | PASS | both succeed | 5 identical, 0 equal, 15 images; html 0 identical, 15 equal |
| VIS-06 | Gas leak maps | Exposure and ELT maps | server.R data_visu_button | same maps as Shiny | command line vs Shiny | PASS | both succeed | 7 identical, 0 equal, 21 images; html 0 identical, 21 equal |
| VIS-07 | Industrial ELT maps | ELT maps of the industrial sites | server.R data_visu_button | same maps as Shiny | command line vs Shiny | PASS | both succeed | 59 identical, 0 equal, 12 images; html 0 identical, 12 equal |
| VIS-08 | Industrial exposure maps | Area of one point | KNOWN_ISSUES VIS-01 | both stop ('missing value where TRUE/FALSE needed') | command line vs Shiny | PASS | both stop: 'missing value where TRUE/FALSE needed' | 59 identical, 0 equal |
| VIS-09 | Weighted maps asked for conflagration | Terrorism-only option | server.R data_visu_button | same behaviour as Shiny (option ignored) | command line vs Shiny | PASS | both succeed | 0 identical, 0 equal |

### Parameter checks (command line only)

| ID | Case | Objective | Source | Expected | Mode | Verdict | Result | Evidence |
|---|---|---|---|---|---|---|---|---|
| PAR-01 | Required parameter missing | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Missing parameter 'hazard_folder' in /Users/waelaalilou/Documents/work/axa/o_r_terrorism_shiny_deletion/outputs/test_campaigns/final_20261226/PAR-01/params_headless.csv' |  |
| PAR-02 | Unknown peril | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Parameter 'peril' must be one of: Terrorism | Conflagration (got 'Flood')' |  |
| PAR-03 | Unknown weighting | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Parameter 'weighting' must be one of: 0 | 1 | 2 (got '3')' |  |
| PAR-04 | Unknown interpolation | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Parameter 'interpolation' must be one of: linear | spline | x_log_linear (got 'cubic')' |  |
| PAR-05 | Folder not found | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Folder of parameter 'elt_folder' not found: /Users/waelaalilou/Documents/work/axa/o_r_terrorism_shiny_deletion/inputs/does_not_exist' |  |
| PAR-06 | File not found | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'File of parameter 'mapping_clymene_file' not found: /Users/waelaalilou/Documents/work/axa/o_r_terrorism_shiny_deletion/inputs/does_not_exist.csv' |  |
| PAR-07 | Output folder inside an input folder | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Output folder /Users/waelaalilou/Documents/work/axa/o_r_terrorism_shiny_deletion/inputs/frozen/elt_te/26-12-26_08-34-21 overlaps with input /Users/waelaalilou/Documents/work/axa/o_r_terrorism_shiny_deletion/inputs/frozen/elt_te. Choose an output folder outside the inputs.' |  |
| PAR-08 | Not a boolean | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Parameter 'save_full_yelt' must be TRUE or FALSE, got 'yes'' |  |
| PAR-09 | mapping_folder with the default mapping | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'mapping_folder is only used with mapping_mode = custom' |  |
| PAR-10 | Pass 2 on a folder that is not a pass-1 output | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'import_output_folder must be the output folder of the custom pass 1 (headless_import_state.RData not found)' |  |
| PAR-11 | Conflagration without conflagration_peril | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Missing parameter 'conflagration_peril' in /Users/waelaalilou/Documents/work/axa/o_r_terrorism_shiny_deletion/outputs/test_campaigns/final_20261226/PAR-11/params_headless.csv' |  |
| PAR-12 | Exposure folder without RData | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'mapped_exposure_folder must contain exactly one *Model_inputs_ready.RData file: /Users/waelaalilou/Documents/work/axa/o_r_terrorism_shiny_deletion/inputs/terrorism/areas' |  |
| PAR-13 | Nothing to visualise | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Nothing to do: set at least one visualise_* parameter to TRUE' |  |
| PAR-14 | Unknown tonnage resolution | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Parameter 'tonnage_resolution' must be one of: as FY20 | 8 | 12 | 25 | 50 | 100 | Unknown (got '13')' |  |
| PAR-17 | Not a number | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Parameter 'yelt_trials' must be a number, got '50k'' |  |
| PAR-18 | Not a number (ELT) | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Parameter 'dr_threshold' must be a number, got '0,7'' |  |
| PAR-15 | Duplicated parameter | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Duplicated parameters in /Users/waelaalilou/Documents/work/axa/o_r_terrorism_shiny_deletion/outputs/test_campaigns/final_20261226/PAR-15/params_headless.csv: weighting' |  |
| PAR-16 | Wrong columns in the parameter file | Check of the parameter file before anything is written | headless/common.R, run_*.R | stops with a message naming the parameter, nothing written | command line only, must stop | PASS | stops: 'Parameter file must have the columns PARAMETER and VALUE: /Users/waelaalilou/Documents/work/axa/o_r_terrorism_shiny_deletion/outputs/test_campaigns/final_20261226/PAR-16/params_headless.csv' |  |

### Parameter templates

| ID | Case | Objective | Source | Expected | Mode | Verdict | Result | Evidence |
|---|---|---|---|---|---|---|---|---|
| TPL-01 | Import template | A template filled with the test values (all defaults written out) | templates/parameters_import.csv | same outputs as Shiny and as IMP-01 | command line vs Shiny | PASS | both succeed | 1 identical, 2 equal, 2 images; html 0 identical, 2 equal |
| TPL-02 | ELT template | A template filled with the test values (all defaults written out) | templates/parameters_elt.csv | same ELT as Shiny | command line vs Shiny | PASS | both succeed | 4 identical, 0 equal |
| TPL-03 | YELT template | A template filled with the test values (all defaults written out) | templates/parameters_yelt.csv | same outputs as Shiny and as YLT-01 | command line vs Shiny | PASS | both succeed | 26 identical, 1 equal |
| TPL-04 | Visualisation template | A template filled with the test values (all defaults written out) | templates/parameters_visualisation.csv | same maps as Shiny | command line vs Shiny | PASS | both succeed | 7 identical, 0 equal, 21 images; html 0 identical, 21 equal |

## How to reproduce

See `tests/README.md`.
