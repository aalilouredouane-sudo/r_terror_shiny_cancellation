# User guide - Terrorism & Conflagration tool (command line)

This guide explains how to run the PS6 CAT Man-Made Terrorism & Conflagration (TC) tool without
its Shiny interface. The model is unchanged. The FY26 R Shiny user guide still describes the
model and the meaning of the parameters; this guide replaces its "how to click" parts.

Contents:
1. [Overview](#1-overview)
2. [Installation](#2-installation)
3. [Running a step](#3-running-a-step)
4. [Step 1 - Import](#4-step-1---import)
5. [Step 2 - ELT](#5-step-2---elt)
6. [Step 3 - YELT](#6-step-3---yelt)
7. [Supplementation](#7-supplementation)
8. [Data visualisation](#8-data-visualisation)
9. [Input file formats](#9-input-file-formats)
10. [Outputs](#10-outputs)
11. [Troubleshooting](#11-troubleshooting)

## 1. Overview

Perils: Terrorism (TE), Conflagration (CF) - gas leak and industrial site failure.

| Step | Script | Reads | Writes |
|------|--------|-------|--------|
| 1 - Import | `run_import.R` | Clymene o-files (+ Notus cube) | exposure RData |
| 2 - ELT | `run_elt.R` | exposure RData, areas | one ELT per area |
| 3 - YELT | `run_yelt.R` | ELTs, areas + allocation, hazard, Clymene mapping (+ supplementation) | catfiles, reports |
| Visualisation | `run_visualisation.R` | exposure RData, areas, ELTs | html maps |

Each step is run on its own, with its own parameter file. A step reads the output folder of the
previous step:

```
Import  ->  <import run>/Inputs/Exposures         = mapped_exposure_folder of the ELT
ELT     ->  <elt run>/ELT/ELT_Central             = elt_folder of the YELT
YELT    ->  <yelt run>/YELT/YELT_Central          = catfiles and reports
```

The ELT is the long step (several hours on a real entity). The import and the YELT take
minutes.

Not available in this version: the AoC (analysis of change) and the full run (all steps in one
click).

## 2. Installation

1. **R 3.5.2.** Install it next to any other R version. Do not use R 4 or later: some data
   are read differently and the results change.
2. **R packages.** The list is `hl_required_packages` in `headless/common.R` (the same list as
   the Shiny tool). A run stops at once with the names of the missing packages. dplyr must be
   1.0 or later.
3. **DistributionS4** (internal AXA package), used by the supplementation. When it is not
   installed, a recoded version (`headless/DistributionS4_fallback.R`) is used and the console
   says so.
4. **pandoc**, for the html maps of the import and of the visualisation. It comes with RStudio.
   Outside RStudio, set the environment variable `RSTUDIO_PANDOC` to the folder of `pandoc.exe`,
   for example:

   ```
   set RSTUDIO_PANDOC=C:\Program Files\RStudio\bin\pandoc
   ```
5. **rgdal**, for the maps of the visualisation only.

## 3. Running a step

1. Copy the template of the step from [templates/](templates/) and fill it in.
2. Run it with `Rscript` (from any folder):

```
"C:\Program Files\R\R-3.5.2\bin\Rscript.exe" C:\TC\tool\run_import.R C:\TC\params\parameters_import.csv
```

### Parameter files

- CSV with two columns, `PARAMETER` and `VALUE`.
- Lines starting with `#` are comments.
- An empty or missing optional parameter takes its default (the default of the Shiny
  interface).
- Paths can use `/` or `\`.
- Every parameter is checked before anything is written: a wrong value, a missing folder or a
  missing file stops the run with a message that names the parameter.

Parameters of every step:

| Parameter | Required | Default | Meaning |
|-----------|----------|---------|---------|
| `output_folder` | yes | | Root folder of the outputs. It must exist and must not be inside an input folder. |
| `entity_name` | no | AXA | Entity ISO3 short name. |
| `peril` | yes | | `Terrorism` or `Conflagration`. |
| `currency` | no | EUR | Currency ISO3 code. |

### Console and log

Each run creates a new folder `<output_folder>/<dd-mm-yy_HH-MM-SS>/`. The console shows the
main steps with their time:

```
TC headless - YELT - Terrorism
[10:12:03] Loading the R packages
Output : C:/TC/outputs/26-12-26_10-12-05
Log    : C:/TC/outputs/26-12-26_10-12-05/headless_yelt_log.txt
[10:12:05] Reading the ELT, the areas and the hazard generator
[10:12:06] Simulating the YELT (500 000 years)
[10:13:40] Downsizing, catfiles and reports
[10:14:02] YELT ready in C:/TC/outputs/26-12-26_10-12-05/YELT/YELT_Central
[10:14:02] Done in 2 min.
```

The run folder also holds:
- `headless_<step>_log.txt`: everything the tool printed (the same messages as the Shiny
  console), the R version, the start and end times;
- `headless_parameters_<file name>.csv`: a copy of the parameter file.

When a run stops with an error, the console shows the error and the path of the log. The log
also has the call stack, which shows where the error happened. During the ELT, the parallel
workers write their own lines directly in the console.

## 4. Step 1 - Import

Reads the Clymene o-files, maps each site to a segment and a STEC LoB, and saves the exposure
as an RData for the ELT.

| Parameter | Required | Default | Meaning |
|-----------|----------|---------|---------|
| `exposure_folder` | yes | | Folder of the Clymene o-files (`output.FILE_*.txt`). |
| `conflagration_peril` | Conflagration | | `Gaz leak` or `Industrial site failure`. |
| `notus_cube` | no | | Notus cube (CSV) for the AXA XL exposure, see [9.7](#97-notus-cube). |
| `clymene_peril_iso2` | no | | Forces the Clymene peril iso2 code. |
| `site_file_split` | no | 1000000 | Number of sites per mapping file. |
| `industrial_extraction_threshold` | no | 10000000 | Industrial site failure: minimum value of a Seveso 2 site to be modelled. |
| `mapping_mode` | no | default | `default` or `custom`. |
| `mapping_folder` | custom, pass 2 | | Edited copy of the mapping files. |
| `import_output_folder` | custom, pass 2 | | Output folder of pass 1. |

### Default mapping (recommended)

One run. The site mapping files are written with the default SEGMENT, STEC_LOB and MULTISITE,
read back unchanged, and the RData is saved in `Inputs/Exposures/`. This is the same as clicking
"Generate RData" in Shiny without editing the files.

### Custom mapping (two runs)

Use it only when the default SEGMENT, STEC_LOB or MULTISITE must be changed.

1. **Pass 1**: `mapping_mode,custom`, `mapping_folder` and `import_output_folder` empty. The run
   writes `<run folder>/Segment_and_STEC_LoBs_mapping_r/Full_exposed_sites_list_..._<n>.csv` and
   stops. The console tells what to do next.
2. Copy that folder and edit the copy (columns SEGMENT, STEC_LOB, MULTISITE, see [9.8](#98-site-mapping-files)).
3. **Pass 2**: the same parameter file, plus `mapping_folder` = the edited copy and
   `import_output_folder` = the pass-1 run folder. The RData is written in the pass-1 run folder.

Rules for the edited files:
- keep the file names and the columns;
- do not remove or duplicate a site: a removed site is dropped and a duplicated site is counted
  twice, without warning (KNOWN_ISSUES IMP-03, IMP-04);
- every row needs a SEGMENT and a STEC_LOB, otherwise pass 2 stops with "Mapping uncomplete";
- the tool removes `_` and spaces from SEGMENT and replaces spaces by `.` in STEC_LOB. Use the
  cleaned keys in the Clymene mapping of the YELT.

### Industrial site failure

The import also extracts the Seveso 2 sites above `industrial_extraction_threshold` and writes
`<run folder>/Industrial_sites_areas/`: one area file per site and `YELT_areas_allocation.csv`
with `Sev_type = SevXX`. This folder is the `area_folder` of the ELT. Before the YELT, copy it and
rename `SevXX` in the allocation to the name of the industrial severity file (see [9.3](#93-hazard-generator)).

## 5. Step 2 - ELT

Computes, for every point of every area and every TNT charge, the loss of each segment and LoB.

| Parameter | Required | Default | Meaning |
|-----------|----------|---------|---------|
| `mapped_exposure_folder` | yes | | `Inputs/Exposures` of the import run (one `*Model_inputs_ready.RData`). |
| `area_folder` | yes | | Area files ([9.1](#91-area-files)). Industrial: `Industrial_sites_areas` of the import run. |
| `conflagration_peril` | Conflagration | | `Gaz leak` or `Industrial site failure`. |
| `tonnage_resolution` | no | 12 | Number of TNT charges per point: `as FY20`, `8`, `12`, `25`, `50` or `100`. `Unknown` is offered by Shiny but stops the ELT (KNOWN_ISSUES ELT-04). |
| `dr_threshold` | no | 0.7 | A damage ratio at or above it is set to 1 (total destruction). |
| `area_grid_resolution` | no | 200 | Area grid resolution, in metres. |
| `industrial_site_surface` | no | 200 | Industrial site failure: site surface. |
| `industrial_grid_resolution` | no | 40 | Industrial site failure: grid resolution. |
| `threads` | no | 0 | Number of cores. 0 = all logical cores minus 2. |
| `job_size` | no | 50 | Grid points per parallel job. |

The ELT files are written in `<run folder>/ELT/ELT_Central/`, one per area:
`MM_<entity>_<peril>_ELT_<currency>_<area>.csv`.

## 6. Step 3 - YELT

Simulates the events of each year (frequency, area, TNT charge, epicentre), reads their losses in
the ELTs, then downsizes the simulation to the catfiles.

| Parameter | Required | Default | Meaning |
|-----------|----------|---------|---------|
| `elt_folder` | yes | | `ELT/ELT_Central` of the ELT run. |
| `area_folder` | yes | | Area files and `YELT_areas_allocation.csv` ([9.2](#92-area-allocation)). |
| `hazard_folder` | yes | | Frequency and severity files ([9.3](#93-hazard-generator)). |
| `mapping_clymene_file` | yes | | Clymene mapping ([9.4](#94-clymene-mapping)). |
| `weight_referential_file` | no | `www/WEIGHTS_DISTRIBUTION.xlsx` | Weight referential of weighting 1. |
| `yelt_trials` | no | 500000 | Number of simulated years. Must be a multiple of 50 000 (the catfiles hold 50 000 years, KNOWN_ISSUES YELT-21). |
| `weighting` | no | 0 | 0 = equiprobable points; 1 = predefined weights (OSM targets of the area files); 2 = weights from the area profiles. |
| `interpolation` | no | linear | `linear`, `spline` or `x_log_linear`. |
| `severity_floor` | no | 0 | Lowest simulated TNT charge, in kg. |
| `pgf`, `pea`, `dqr` | no | 0 | Portfolio Growth Factor, Portfolio Exposure Adjustment, Data Quality Risk. The losses are multiplied by (1+PGF)(1+PEA)(1+DQR). |
| `loss_materiality_threshold` | no | 50000 | Simulated losses below this amount are neglected. |
| `mf_correlation` | no | 0.00 | Correlation coefficient for the miss factors. |
| `start_event_id` | no | 1 | First event ID of the catfiles. |
| `save_full_yelt` | no | FALSE | Also save the full-size YELT. |
| `run_supplementation` | no | FALSE | Adds non-property LoBs, see [7](#7-supplementation). |

Notes:
- Weighting 2 stops in the code received, in Shiny too (KNOWN_ISSUES YELT-11, YELT-12). It
  will be removed.
- Only the linear interpolation is used in production. The ELT must hold every wanted TNT
  charge (`tonnage_resolution`).
- Every LoB of the Clymene mapping must be in the ELTs, otherwise the YELT stops with "Some
  items of .SDcols are not column names" (KNOWN_ISSUES YELT-01).
- Every LoB of the ELTs must be in the Clymene mapping. If one is missing, the console shows "LoB
  mapping is not valid, please contact GRM" but the run **goes on** and the catfiles leave that
  LoB out (KNOWN_ISSUES YELT-25). Treat this message as an error.
- The tool does not check these inputs; each one stops the YELT with a message that does not
  name the cause:
  - every area of `YELT_areas_allocation.csv` needs a frequency file and an ELT (YELT-18);
  - the ELTs of all areas must have the same LoB columns (YELT-20);
  - the severity cap must not exceed the largest TNT of the ELT, and the floor must stay below
    the cap (YELT-17);
  - no frequency may be zero (YELT-16);
  - with weighting 1, every area name must be in the weight referential (YELT-19);
  - industrial YELT: `SevXX` must be renamed in the allocation (YELT-22).

## 7. Supplementation

Adds non-property LoBs (health, workers' compensation, life...) to the catfiles, correlated with
the property losses. Parameters of the YELT:

| Parameter | Required | Default | Meaning |
|-----------|----------|---------|---------|
| `run_supplementation` | yes | FALSE | TRUE to supplement. |
| `supplementation_folder` | yes | | Folder of the supplementation inputs ([9.5](#95-supplementation-inputs)). |
| `supplementation_format` | no | English | CSV format of the inputs: `English` (`,` and `.`), `French` (`;` and `,`), `German` (`;` and `.`). |
| `supplementation_correlation` | no | 0.75 | Correlation between the property and non-property parts. Must be below 1 (YELT-23). |
| `supplementation_distributions` | fitted LoBs | | Severity distribution of each fitted LoB ([9.6](#96-supplementation-distributions)). |

Two kinds of LoBs:
- **fitted LoBs**, given by loss scenarios (`Multiline_loss_scenarios.csv`): a frequency and a
  severity distribution are fitted. In Shiny the user picked the distribution in the "Severity
  choice" tab; here it is read from the `supplementation_distributions` file, checked before
  the simulation. The fit diagnostics shown in Shiny (graphs and tables) are saved in
  `<run folder>/Supplementation_fit/<RunID>/<LoB>/`;
- **custom LoBs**, given by a loss distribution (`Multiline_loss_custom.csv`): nothing to choose.

Limits:
- one supplementation folder holds fitted LoBs or custom LoBs, not both (KNOWN_ISSUES YELT-06);
- only one custom LoB works: with two or more, the run stops (YELT-24);
- with several RunIDs, only the first RunID is fitted (YELT-07): the console then warns that no
  catfile was written;
- the scenario return periods must be above 1/λ, λ being the event frequency of the YELT;
  below that, the fit is degenerate without warning (YELT-09).

The supplemented LoBs need their rows in the Clymene mapping.

## 8. Data visualisation

| Parameter | Required | Default | Meaning |
|-----------|----------|---------|---------|
| `visualise_exposure` | no | FALSE | Exposure maps per area. Needs `mapped_exposure_folder` and `area_folder`. |
| `visualise_elt` | no | FALSE | ELT cost maps per area and TNT charge. Needs `elt_folder`. |
| `visualise_weighted_maps` | no | FALSE | Terrorism: weighted maps per TNT class. Needs `elt_folder` and `area_folder`. |
| `weight_referential_file` | no | `www/WEIGHTS_DISTRIBUTION.xlsx` | Weight referential of the weighted maps. |
| `elt_conflagration_type` | no | Gaz leak | Conflagration ELT maps: `Gaz leak` or `Industrial site failure`. |

At least one `visualise_*` must be TRUE. The industrial exposure map stops, in Shiny too
(KNOWN_ISSUES VIS-01): use `visualise_exposure,FALSE` for industrial sites.

## 9. Input file formats

### 9.1 Area files

One CSV per area, named `<area>.csv`. For weighting 1, the area name must be the OSM city name
(`www/Referentiel_villes_osm.csv`). The first column is a row index:

```
V1,lon,lat,PROFILE,WEIGHT
1,6.11126923076923,46.2014102564103,Neutral,_EDU_0.00625_TRA_0.006
2,6.11126923076923,46.205,Neutral,_TRA_0.0041
```

- `PROFILE`: area profile of the point (`Neutral` by default; profiles of the sheet
  `YELT_AREA_PROFILE` of `www/CLYMENE_REFERENCE_TABLES.xlsx`).
- `WEIGHT`: OSM targets of the point and their weights (`_<target>_<weight>...`), used by
  weighting 1; with weighting 0 every point has the same weight.

Industrial site failure: the area files are written by the import (min and max of the site
coordinates).

### 9.2 Area allocation

`YELT_areas_allocation.csv`, in the area folder of the YELT. No header; one column per area:

```
MACRO_zone,CHE,CHE,CHE
Area,Bern,Geneva,Zurich
Sev_type,Terror,Terror,Terror
RunID1,0.2668,0.1761,0.5571
```

- `MACRO_zone`: frequency zone of the area: there must be a frequency file for it.
- `Area`: name of the area file (without `.csv`).
- `Sev_type`: severity type of the area: there must be a severity file for it.
- one row per RunID: share of the events of the macro zone that fall in each area. Each RunID
  gives one YELT program (one catfile set).

### 9.3 Hazard generator

The hazard folder holds:
- one frequency file per macro zone, named `<anything>_Frequency_<MACRO_zone>.csv`: one row with
  `mean` and `var`. Poisson when mean >= var, negative binomial otherwise.

  ```
  "","mean","var"
  "1",0.09,0.1027
  ```
- one severity file per severity type, named `<anything>_Severity_<Sev_type>.csv`: the TNT
  charge (kg). Row 1 = uniform part (min, max, -, weight); row 2 = GPD part (xi, mu, beta,
  weight, cap).

  ```
  "","sev_param1","sev_param2","sev_param3","size","b1"
  "1",0,250,NA,0.7,NA
  "2",0.8,250,150,0.3,20001
  ```

The name after the last `_` must match the allocation exactly.

### 9.4 Clymene mapping

Maps each segment and STEC LoB of the ELTs to the Clymene catfile LoB:

```
LobSTEC,Segment,Entity,Network,BusinessUnit,LoBName,Harp_Clymene_Lob
US,Property,AXA_VERSICHERUNGEN_AG,AGENT,US_95000,PROPERTY_COM,Property_AXA_VERSICHERUNGEN_AG#PROPERTY_COM#US_95000#AGENT
```

`Harp_Clymene_Lob` is the STEC_LOB key of the import, `LobSTEC` the catfile LoB.

### 9.5 Supplementation inputs

Multiline format, CSV in the format of `supplementation_format`:

| File | Content |
|------|---------|
| `Multiline_loss_scenarios.csv` | fitted LoBs: `LoBName,Threshold,RP1,Loss_RP1,RP2,Loss_RP2,Limit` |
| `Multiline_loss_custom.csv` | custom LoBs: `Percentile,<LoB 1>,<LoB 2>...` (percentiles 0 to 1) |
| `Multiline_miss_factors.csv` | `LoBName,MissFactor` |
| `Multiline_severity_correlation_matrix.csv` | correlation matrix of the LoBs (row and column names = LoBName) |

### 9.6 Supplementation distributions

One row per fitted LoB:

```
LoBName,Dist
Supp_Health,Weibull
Supp_WorkersComp,Pareto Right Truncated
```

`Dist`: `Lognormale`, `Weibull`, `Generalized Pareto` or `Pareto Right Truncated` (the Shiny
labels such as `2/ NB - Weibull` are also accepted). Every fitted LoB must be listed once; a LoB
listed but not fitted is ignored with a warning.

### 9.7 Notus cube

Net exposure of the AXA XL sites, one row per site and coverage (B, C, I):

```
SiteId,Coverage,GulExposure,NetExposure
2616299983,B,0,0
2616299983,C,19400,18900
```

The format is the one read by `icd/1 - load_exposure_data_1.R`. A site or a coverage missing from
the cube is dropped, and a duplicated row is counted twice, without warning (KNOWN_ISSUES
IMP-14 to IMP-18).

### 9.8 Site mapping files

Written by the import (pass 1 of the custom mapping), one row per site:
`ContractId,LayerOriginalId,Id,OriginalId,Country,Client_name,Entity,Network,BusinessUnit,LoBName,NIV,Occupancy,SEGMENT,STEC_LOB,MULTISITE`.
Only SEGMENT, STEC_LOB and MULTISITE may be edited. MULTISITE must stay `TRUE` or `FALSE`: Excel with French settings saves `VRAI`/`FAUX`, which the tool reads as "not multisite" without warning (KNOWN_ISSUES IMP-19). After saving from Excel, replace `VRAI`/`FAUX` by `TRUE`/`FALSE`. The `;` separator written by Excel is accepted.

## 10. Outputs

### Import

| File | Content |
|------|---------|
| `Inputs/Exposures/<entity>_<peril>_Model_inputs_ready.RData` | exposure for the ELT |
| `Segment_and_STEC_LoBs_mapping_r/` | site mapping files |
| `Ren_YY_..._premapping_exposure_summary.xlsx` | exposure summary |
| `Ren_YY_..._Clymene_ofiles_import_Non_empty_fields_report.xlsx` | filled fields of the o-files |
| `Ren_YY_..._Map_*.html` | maps of the number of sites and of the NIV per city |
| `Industrial_sites_areas/` | industrial site failure: areas of the extracted sites |

### ELT

`ELT/ELT_Central/MM_<entity>_<peril>_ELT_<currency>_<area>.csv`: one row per point and TNT
charge. Columns: `LAT, LON, TNT, WEIGHT, PROFILE` (point, charge and weight of the area file),
`NIV_AXA, NIV_200, NIV_1000` (exposure metrics around the point), then one loss column per
STEC_LOB key of the import. The inputs used are copied in `Inputs/`.

### YELT

In `YELT/YELT_Central/`:

| File | Content |
|------|---------|
| `YELT_downsized_final/<RunID>/f1_*.csv`, `f2_*.csv` | catfiles: `YEAR, EVENTID` and one loss column per LoB; f1 = `;` and decimal `,`, f2 = `,` and decimal `.`. One file per segment, plus `pool_property` and `no_segment`. |
| `YELT_downsized_final/<RunID>/RenYY_..._Results_template_<RunID>.xlsx` | result report |
| `YELT_downsized_final/<RunID>/..._downsizing_convergence.csv` | downsizing checks |
| `YELT_full_size/` | KPI and 99.5 scenario of the full simulation (and the full YELT if `save_full_yelt`) |

Also: `Input_parameters.csv` (all the parameters of the run), `Inputs/` (copies of the inputs),
and with supplementation `Outputs/`, `Supp/` and `Supplementation_fit/`.

### Visualisation

`Exposure_maps/`, `TNT_cost_maps/` and `weighted_maps_visu/`: html maps.

## 11. Troubleshooting

| Message | Cause | What to do |
|---------|-------|------------|
| `Missing parameter 'x'` | a required parameter is empty | fill it in |
| `Parameter 'x' must be one of: ...` | value not allowed | use one of the listed values |
| `Folder/File of parameter 'x' not found` | wrong path | check the path |
| `Output folder ... overlaps with input ...` | the output folder is inside an input folder | choose another output folder |
| `Missing R packages: ...` | packages not installed | install them for R 3.5.2 |
| `Mapping uncomplete` (import) | an empty SEGMENT or STEC_LOB in the mapping files, or a site count that is an exact multiple of `site_file_split` (IMP-01) | fill the empty cells / change `site_file_split` |
| `Some items of .SDcols are not column names` (YELT) | a LoB of the Clymene mapping is not in the ELTs | remove that row from the mapping |
| `The supplementation fits these LoBs: ...` | no `supplementation_distributions` file | give one |
| `No distribution given ... for the fitted LoB(s)` | a fitted LoB is missing from the file | add it |
| `object 'area_weights_methods' not found` / `non-numeric argument` | weighting 2 | use weighting 0 or 1 |
| `missing value where TRUE/FALSE needed` (visualisation) | industrial exposure map | set `visualise_exposure,FALSE` |

The full list of known issues is in [KNOWN_ISSUES.md](KNOWN_ISSUES.md).
