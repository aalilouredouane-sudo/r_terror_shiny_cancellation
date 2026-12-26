# PS6 CAT Man-Made - Terrorism & Conflagration (command line R)

The Terrorism & Conflagration (TC) tool without its Shiny interface. Each step runs from the
command line with a parameter file. The model code is the original one: same computations, same
outputs, and the known bugs are kept as they are.

This version is the reference for the Python migration.

## Quick start

1. Install R 3.5.2 and the packages of the tool ([USER_GUIDE.md, section 2](USER_GUIDE.md#2-installation)).
2. Copy a template from [templates/](templates/) and fill it in.
3. Run each step on its own:

```
"C:\Program Files\R\R-3.5.2\bin\Rscript.exe" run_import.R        parameters_import.csv
"C:\Program Files\R\R-3.5.2\bin\Rscript.exe" run_elt.R           parameters_elt.csv
"C:\Program Files\R\R-3.5.2\bin\Rscript.exe" run_yelt.R          parameters_yelt.csv
"C:\Program Files\R\R-3.5.2\bin\Rscript.exe" run_visualisation.R parameters_visualisation.csv
```

| Step | Script | Replaces the Shiny tab | Main output |
|------|--------|------------------------|-------------|
| 1 - Import | `run_import.R` | Import Clymene data | exposure RData |
| 2 - ELT | `run_elt.R` | ELT | one ELT per area |
| 3 - YELT | `run_yelt.R` | YELT, Supplementation, Severity choice | catfiles and reports |
| Visualisation | `run_visualisation.R` | Data visualisation | html maps |

## Documentation

| Document | Content |
|----------|---------|
| [USER_GUIDE.md](USER_GUIDE.md) | installation, every parameter, input formats, outputs, troubleshooting |
| [templates/](templates/) | one parameter file per step, with every parameter and its default |
| [KNOWN_ISSUES.md](KNOWN_ISSUES.md) | bugs and limits of the tool (kept as they are), decisions for the Python migration |
| [tests/README.md](tests/README.md) | the tests that prove the command line version behaves like the Shiny tool |

Not covered: the AoC (analysis of change) and the full run.

## Repository layout

| Path | Content |
|------|---------|
| `run_*.R` | the command line runners, one per step |
| `headless/` | code shared by the runners: parameters, output folder, console and log, packages, DistributionS4 fallback |
| `start/`, `icd/`, `elt/`, `yelt/`, `supplementation/`, `data_visualisation/`, `www/` | original model code and referentials |
| `server.R`, `ui.R`, `app.R` | original Shiny interface, kept as the reference of the tests |
| `templates/` | parameter templates |
| `tests/` | tests against the original Shiny tool, and their evidence |

The runners set the same global variables as the Shiny server and source the same model scripts
in the same order. Changes to the original model code (commit d910101 holds it unchanged):
- the 9 unofficial seeds of the convergence study are commented out in
  `yelt/3 - yelt_generation.R` and `yelt/3 - report_downsizing.R` (tag
  `[convergence study, unofficial seed disabled]`; the `rm()` calls list the seed-0 objects
  only). Production uses one seed;
- `icd/1 - load_exposure_data_1.R` and `icd/1 - load_mapped_data.R` (lines tagged
  `# headless: was ...`): the site mapping files are written in the run output folder
  (`mapping_data_path`) instead of the exposure folder, so that a run never writes into its
  inputs (KNOWN_ISSUES IMP-08). The tests run the Shiny reference with the original version of
  these two files.
