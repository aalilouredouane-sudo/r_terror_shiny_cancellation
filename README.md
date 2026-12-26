# PS6 CAT Man-Made - Terrorism & Conflagration (headless R)

The Terrorism & Conflagration (TC) tool without its Shiny interface. Each step runs from the
command line with a parameter file. The model code is the original one: same computations,
same outputs, and the known bugs are kept as they are (see [KNOWN_ISSUES.md](KNOWN_ISSUES.md)).

This version is the reference for the Python migration.

Perils covered:
- Terrorism (TE);
- Conflagration (CF): gas leak, industrial site failure.

## Steps

| Step | Script | Shiny tab it replaces | Main output |
|------|--------|-----------------------|-------------|
| 1 - Import | `run_import.R` | Import Clymene data | `Inputs/Exposures/<entity>_<peril>_Model_inputs_ready.RData` |
| 2 - ELT | `run_elt.R` | ELT | `ELT/ELT_Central/` |
| 3 - YELT | `run_yelt.R` | YELT (and supplementation) | `YELT/YELT_Central/` |
| Visualisation | `run_visualisation.R` | Data visualisation | `Exposure_maps/`, ELT and weighted maps |

The steps are run one by one, not as a full run. Each step reads the output folder of the
previous one, given in its parameter file:

```
run_import.R  ->  <import run>/Inputs/Exposures      ->  mapped_exposure_folder (ELT)
run_elt.R     ->  <elt run>/ELT/ELT_Central          ->  elt_folder (YELT)
run_yelt.R    ->  <yelt run>/YELT/YELT_Central
```

## Requirements

- **R 3.5.2**, the production version. Other versions are not supported: `fread` and
  `integer64` behave differently in R 4.
- The R packages listed in `headless/common.R` (`hl_required_packages`). The script stops at
  start with the list of the missing ones. dplyr must be 1.0 or later (KNOWN_ISSUES ENV-02).
- `DistributionS4` (internal AXA package), used by the supplementation only. Without it, a
  fallback in `headless/DistributionS4_fallback.R` is used (KNOWN_ISSUES ENV-01).
- For the html maps: pandoc, and `rgdal` for the visualisation. Pandoc comes with RStudio;
  outside RStudio, set the `RSTUDIO_PANDOC` environment variable to the folder that holds
  `pandoc.exe`.

## Running a step

1. Copy the template of the step from [templates/](templates/) and fill it in.
2. Run, from any folder:

```
"C:\Program Files\R\R-3.5.2\bin\Rscript.exe" C:\TC\tool\run_import.R C:\TC\params\parameters_import.csv
```

Each run creates a new folder `<output_folder>/<dd-mm-yy_HH-MM-SS>/` with:
- the outputs of the step;
- `headless_<step>_log.txt`: everything the tool printed, with start and end time;
- `headless_parameters_<file name>.csv`: a copy of the parameter file.

The output folder must not be inside an input folder (the script checks it and stops).

## Parameter files

CSV with two columns, `PARAMETER` and `VALUE`. Lines starting with `#` are comments. An
empty or missing optional parameter takes its default, which is the default of the Shiny
interface. Paths can use `/` or `\`.

Templates, with every parameter, its choices and its default:

| Template | Step |
|----------|------|
| [templates/parameters_import.csv](templates/parameters_import.csv) | Import |
| [templates/parameters_elt.csv](templates/parameters_elt.csv) | ELT |
| [templates/parameters_yelt.csv](templates/parameters_yelt.csv) | YELT |
| [templates/parameters_visualisation.csv](templates/parameters_visualisation.csv) | Visualisation |
| [templates/supplementation_distributions.csv](templates/supplementation_distributions.csv) | YELT, fitted supplementation |

Common to every step:

| Parameter | Required | Default | Meaning |
|-----------|----------|---------|---------|
| `output_folder` | yes | | Root folder of the outputs. Must exist. |
| `entity_name` | no | AXA | Entity ISO3 short name. |
| `peril` | yes | | `Terrorism` or `Conflagration`. |
| `currency` | no | EUR | Currency ISO3 code. |

## Step 1 - Import

| Parameter | Required | Default | Meaning |
|-----------|----------|---------|---------|
| `exposure_folder` | yes | | Folder of the Clymene o-files. |
| `conflagration_peril` | Conflagration | | `Gaz leak` or `Industrial site failure`. |
| `notus_cube` | no | | Notus cube (CSV) for the AXA XL exposure. |
| `clymene_peril_iso2` | no | | Forces the Clymene peril iso2 code. |
| `site_file_split` | no | 1000000 | Number of sites per mapping file. |
| `industrial_extraction_threshold` | no | 10000000 | Industrial site failure: threshold to extract a Seveso 2 site. |
| `mapping_mode` | no | default | `default` or `custom`. |
| `mapping_folder` | custom, pass 2 | | Edited copy of `Segment_and_STEC_LoBs_mapping_r`. |
| `import_output_folder` | custom, pass 2 | | Output folder of pass 1. |

**Default mapping (recommended).** One run. The site mapping files are written with their
default SEGMENT, STEC_LOB and MULTISITE, read back, and the RData is saved. This gives the same
result as clicking "Generate RData" in Shiny without editing the files.

**Custom mapping (two runs).**
1. Pass 1: `mapping_mode,custom`, with `mapping_folder` and `import_output_folder` empty. The run
   stops after writing `<output>/Segment_and_STEC_LoBs_mapping_r/`.
2. Copy that folder and edit the copy. Keep the file names, and do not add or remove sites
   (KNOWN_ISSUES IMP-03, IMP-04).
3. Pass 2: same file, plus `mapping_folder` (the edited copy) and `import_output_folder`
   (the pass 1 output folder). The RData is written into the pass 1 output folder.

**Industrial site failure.** The import also writes `Industrial_sites_areas/` (the area
files of the ELT) and the industrial allocation with `Sev_type = SevXX`. Rename the `SevXX`
in the allocation before the YELT, as in the Shiny tool.

## Step 2 - ELT

| Parameter | Required | Default | Meaning |
|-----------|----------|---------|---------|
| `mapped_exposure_folder` | yes | | `Inputs/Exposures` of the import output (one `*Model_inputs_ready.RData`). |
| `area_folder` | yes | | Area files. Industrial site failure: `Industrial_sites_areas` of the import output. |
| `conflagration_peril` | Conflagration | | `Gaz leak` or `Industrial site failure`. |
| `tonnage_resolution` | no | 12 | `as FY20`, `8`, `12`, `25`, `50`, `100` or `Unknown`. |
| `dr_threshold` | no | 0.7 | Damage ratio at or above which the site is destroyed (DR = 1). |
| `area_grid_resolution` | no | 200 | Area grid resolution, in metres. |
| `industrial_site_surface` | no | 200 | Industrial site failure: site surface. |
| `industrial_grid_resolution` | no | 40 | Industrial site failure: grid resolution. |
| `threads` | no | 0 | Number of cores. 0 = all logical cores minus 2. |
| `job_size` | no | 50 | Grid points per parallel job. |

The ELT is the long step: several hours on a real entity (KNOWN_ISSUES ELT-03).

## Step 3 - YELT

| Parameter | Required | Default | Meaning |
|-----------|----------|---------|---------|
| `elt_folder` | yes | | `ELT/ELT_Central` of the ELT output. |
| `area_folder` | yes | | Area files (same as the ELT). |
| `hazard_folder` | yes | | Hazard generator folder. |
| `mapping_clymene_file` | yes | | Clymene mapping (`Mapping_Clymene_STECLoB.csv`). |
| `weight_referential_file` | no | `www/WEIGHTS_DISTRIBUTION.xlsx` | Weight referential (xlsx). |
| `yelt_trials` | no | 500000 | Number of simulated years (full size). |
| `weighting` | no | 0 | 0 = equiprobable, 1 = predefined weights, 2 = from area profiles. |
| `interpolation` | no | linear | `linear`, `spline` or `x_log_linear`. |
| `severity_floor` | no | 0 | Severity floor, in kg TNT. |
| `pgf`, `pea`, `dqr` | no | 0 | Portfolio Growth Factor, Portfolio Exposure Adjustment, Data Quality Risk. |
| `loss_materiality_threshold` | no | 50000 | Simulated losses below this amount are neglected. |
| `mf_correlation` | no | 0.00 | Correlation coefficient for miss factors. |
| `start_event_id` | no | 1 | First event ID. |
| `save_full_yelt` | no | FALSE | Also save the full-size YELT. |
| `run_supplementation` | no | FALSE | Adds the non-property LoBs (supplementation). |
| `supplementation_folder` | supplementation | | Supplementation input folder. |
| `supplementation_format` | no | English | CSV format: `English`, `French` or `German`. |
| `supplementation_correlation` | no | 0.75 | Correlation between property and non-property parts. |
| `supplementation_distributions` | fitted LoBs | | File `LoBName,Dist` (see below). |

Weighting 2 stops in the code received, in Shiny too (KNOWN_ISSUES YELT-11, YELT-12). Only the
linear interpolation is used in production.

**Supplementation.** The folder holds the same inputs as in the Shiny tool. Custom LoBs need
nothing more. For fitted LoBs (scenarios in `Multiline_loss_scenarios.csv`), the severity law
is not chosen on screen: it is given in the file `supplementation_distributions`, one row per
fitted LoB:

```
LoBName,Dist
Supp_Health,Weibull
Supp_WorkersComp,Pareto Right Truncated
```

`Dist` is one of `Lognormale`, `Weibull`, `Generalized Pareto`, `Pareto Right Truncated` (the
Shiny labels such as `2/ NB - Weibull` are also accepted). Every fitted LoB must be listed, once.
The file is checked before the simulation starts. The fit diagnostics (graphs and tables shown
in Shiny) are saved in `Supplementation_fit/<RunID>/<LoB>/`.

Mixing fitted and custom LoBs in the same folder is not handled (KNOWN_ISSUES YELT-06).

## Visualisation

| Parameter | Required | Default | Meaning |
|-----------|----------|---------|---------|
| `visualise_exposure` | no | FALSE | Exposure maps. Needs `mapped_exposure_folder` and `area_folder`. |
| `visualise_elt` | no | FALSE | ELT cost maps. Needs `elt_folder`. |
| `visualise_weighted_maps` | no | FALSE | Terrorism weighted maps. Needs `elt_folder` and `area_folder`. |
| `weight_referential_file` | no | `www/WEIGHTS_DISTRIBUTION.xlsx` | Weight referential (xlsx). |
| `elt_conflagration_type` | no | Gaz leak | Conflagration ELT maps: `Gaz leak` or `Industrial site failure`. |

At least one `visualise_*` must be TRUE. The industrial exposure map stops, in Shiny too
(KNOWN_ISSUES VIS-01).

## Not covered

- AoC (analysis of change): later, as a year-on-year comparison.
- Full run (the 3 steps in one call): each step is run on its own.

## Repository layout

| Path | Content |
|------|---------|
| `run_*.R` | The headless runners (one per step). |
| `headless/` | Code shared by the runners: parameter reading, output folder, log, package loading, DistributionS4 fallback. |
| `start/`, `icd/`, `elt/`, `yelt/`, `supplementation/`, `data_visualisation/`, `www/` | Original model code and referentials. |
| `server.R`, `ui.R`, `app.R` | Original Shiny interface, kept for the parity tests. |
| `templates/` | Parameter templates. |
| `tests/` | Parity tests against the original Shiny tool. |
| `KNOWN_ISSUES.md` | Bugs and limits found, kept as they are, and decisions for the Python migration. |

Changes to the original model code (commit d910101 holds it unchanged):
- the 9 unofficial seeds of the convergence study are commented out in
  `yelt/3 - yelt_generation.R` and `yelt/3 - report_downsizing.R` (tag
  `[convergence study, unofficial seed disabled]`). Production uses one seed.

## Tests

`tests/run_shiny_reference.R` runs the original `server.R` through `shiny::testServer`, with
the same parameter file as the headless runner. `tests/compare_outputs.R` then compares the
two output folders file by file, and `tests/compare_html_widgets.py` compares the html maps.

The results, with the test IDs and the figures, are in
[tests/evidence/README.md](tests/evidence/README.md).
