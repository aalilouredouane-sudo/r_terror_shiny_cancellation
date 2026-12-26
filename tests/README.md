# Tests of the command line TC tool

The tests prove that the command line version gives the same results as the original Shiny
tool, for every case listed in the catalogue, and that its own checks work.

Results: [evidence/TEST_REPORT.md](evidence/TEST_REPORT.md) (and `evidence/test_results.xlsx`).

## Contents

| Path | Content |
|------|---------|
| `cases.py` | the catalogue: every case with its objective, source, expected result and parameters |
| `catalogue.csv`, `cases/<ID>.csv` | written by `cases.py`: one row and one parameter file per case |
| `generators/make_case_inputs.py` | builds the FAKE inputs of the cases (one variant per case) |
| `generators/base/` | scripts that built the base test inputs (o-file subsets, Notus cube, edited mapping, area profiles) |
| `run_cases.py` | runs the cases (command line and Shiny), compares, writes `results.csv` |
| `run_shiny_reference.R` | runs one step of the ORIGINAL `server.R` without a browser (`shiny::testServer`) |
| `compare_outputs.R` | compares two output folders file by file |
| `compare_html_widgets.py` | compares the html maps (after removing their random id) |
| `build_report.py` | builds `evidence/` from one or more campaigns |
| `evidence/` | the report, the workbook and the comparison of each case |
| `evidence/proofs/` | measures of the effect of some known issues (script and result), written by hand |
| `evidence/earlier/` | the tests run one by one before the catalogue (history) |

## Kinds of cases

| Mode | Meaning | Pass when |
|------|---------|-----------|
| parity | run by the command line runner and by the original Shiny server, same parameter file | both end the same way (success or the same error) and every output file is identical or equal |
| hl_error | command line only: a check that Shiny did not have | the run stops before writing anything, with the expected message |
| hl_ok | command line only | the run ends without error |

`check` (optional): a regular expression that must appear in the console or the log of the
command line run (the expected behaviour, e.g. a known bug that is kept).

IDs: `IMP` import, `ELT` ELT, `YLT` YELT, `SUP` supplementation, `VIS` visualisation, `PAR`
parameter checks, `TPL` templates.

The Shiny side runs the original code: `run_cases.py` copies the repository and puts back the
original version (commit d910101) of the two import scripts that the command line version
changed (see the README of the repository). The convergence seeds are disabled on both sides.

## Inputs

The test inputs are in `o_r_terrorism_shiny_deletion/inputs/` (outside the repository); its
README says what is real and what is FAKE. The Clymene o-files are never generated: only real
lines are filtered. Every other input can be FAKE:
- base inputs: `terrorism/`, `conflagration_*/`, `supplementation_FAKE_*`;
- `frozen/`: ELTs and exposure RData produced by earlier runs and proven identical to Shiny,
  used as inputs of the YELT and visualisation cases, so that those cases do not need an ELT run;
- `cases/`: one variant per case, built by `generators/make_case_inputs.py`.

## Running

R 3.5.2 with the packages of the tool, and Python 3 with openpyxl.

```
# 1. inputs of the cases (once, or after changing the generator)
python tests/generators/make_case_inputs.py <inputs>

# 2. catalogue (after changing cases.py)
python tests/cases.py

# 3. a campaign (all cases but the ELT ones; about 1 hour)
python tests/run_cases.py --inputs <inputs> --outputs <campaigns folder> --campaign day --r <path to R 3.5.2>

#    the ELT cases (several hours: run at night)
python tests/run_cases.py --inputs <inputs> --outputs <campaigns folder> --campaign night --night --steps elt --r <R>

#    some cases only
python tests/run_cases.py ... --ids YLT-01,SUP-03

# 4. the report, from one or more campaigns (the last one wins for a case run twice)
python tests/build_report.py <campaigns folder>/day <campaigns folder>/night
```

A campaign is resumed when it is run again with the same name: the cases already PASS are
skipped. `R_LIBS` and `RSTUDIO_PANDOC` are passed to R.

Each case keeps, in `<campaign>/<ID>/`: the parameter files of both sides, both run folders,
both console outputs and the comparison reports.

## Adding a case

1. If it needs new inputs, add a variant in `generators/make_case_inputs.py` and run it.
2. Add the case in `cases.py` (ID, step, peril, title, objective, source, expected, parameters),
   and run `python tests/cases.py`.
3. Run it with `--ids`, then rebuild the report.

Never add a case without its objective, source and expected result.
