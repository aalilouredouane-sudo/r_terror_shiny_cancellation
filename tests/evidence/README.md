# Parity evidence: original Shiny tool vs headless runner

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

## Run times

Measured on the test machine. The exposure is reduced, so these times are not
representative of a real entity.

| Run | Headless | Reference |
|---|---|---|
| ELT Terrorism | 10.3 min | 122 min (run alone) |
| ELT gas leak | 27.7 min | 27.7 min (2 runs at the same time) |
| ELT industrial | 138 min | 138 min (2 runs at the same time) |
| YELT (each peril) | 26-30 s | 20-22 s |

The reference ELT for Terrorism is about 12 times slower than the headless one, run alone
(Bern: 41 min against 3.4 min, same 8 workers, same 24 jobs). The gas leak ELTs, on the same
maps, take the same time with and without Shiny. The cause is not identified (it may come
from running inside `testServer`). To look at when working on the run times.
