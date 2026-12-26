"""Build the edited site mapping files of the Terrorism custom-mapping test.

Usage: python make_custom_mapping_te.py <pass1_mapping_folder> <output_folder>

Edits, as the user guide asks (FY26 user guide, page 16):
- SEGMENT stays Property.
- STEC_LOB = Entity#Network#BusinessUnit, with "_" removed and spaces replaced by ".".
- MULTISITE = TRUE for the MOTOR_PER sites (7 sites), to exercise the multisite flag.
Edge cases, kept on purpose to see how the tool cleans the values:
- the ENGINEERING sites get a space in STEC_LOB ("TEC 77010" instead of "TEC77010");
  load_mapped_data.R turns spaces into ".".
"""
import csv, sys
from pathlib import Path

src, dst = Path(sys.argv[1]), Path(sys.argv[2])
dst.mkdir(parents=True, exist_ok=False)
for f in sorted(src.glob("Full_exposed_sites_list_for_segment_and_STEC_lob_mapping_*.csv")):
    with f.open(newline="") as fh:
        rows = list(csv.DictReader(fh))
        fields = list(rows[0].keys())
    for r in rows:
        key = "#".join(r[c].replace("_", "").replace(" ", ".") for c in ("Entity", "Network", "BusinessUnit"))
        if r["LoBName"] == "ENGINEERING":
            key = key.replace("TEC7", "TEC 7")
        r["STEC_LOB"] = key
        r["SEGMENT"] = "Property"
        if r["LoBName"] == "MOTOR_PER":
            r["MULTISITE"] = "TRUE"
    with (dst / f.name).open("w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=fields, lineterminator="\n")
        w.writeheader(); w.writerows(rows)
    print(f.name, len(rows), "rows")
