"""Build FAKE Terrorism area folders with risk profiles, for the "Update ELT weights" test.

Usage: python make_area_profiles_te.py <areas_folder> <output_folder> <high_label> [--reorder]

Copy of the Terrorism areas where, in Geneva, the first 10 points get the profile
<high_label> and the next 5 points get NoCloseSite. Other points stay Neutral.
<high_label>: "High" (name in the YELT_AREA_PROFILE sheet of the Clymene referential)
or "Highrisk" (name used in the user guide).
--reorder: columns written as lon, lat, WEIGHT, PROFILE with WEIGHT = 1 in every file
(the order the "Update ELT weights" code expects), instead of the GRM order
lon, lat, PROFILE, WEIGHT.
"""
import csv, shutil, sys
from pathlib import Path

src, dst, high = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
reorder = "--reorder" in sys.argv[4:]
shutil.copytree(src, dst)          # fails if dst exists
for f in sorted(dst.glob("*.csv")):
    if f.name == "YELT_areas_allocation.csv":
        continue
    with f.open(newline="") as fh:
        rows = list(csv.reader(fh))
    if f.name == "Geneva.csv":
        for i, r in enumerate(rows[1:], start=1):
            if i <= 10:
                r[3] = high
            elif i <= 15:
                r[3] = "NoCloseSite"
    if reorder:
        rows = [[r[0], r[1], r[2], "WEIGHT" if i == 0 else "1", r[3]] for i, r in enumerate(rows)]
    if f.name == "Geneva.csv" or reorder:
        with f.open("w", newline="") as fh:
            csv.writer(fh, lineterminator="\n").writerows(rows)
    print(f.name, "header:", rows[0], "profiles:", sorted({r[-1] if reorder else r[3] for r in rows[1:]}))
