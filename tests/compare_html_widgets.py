#!/usr/bin/env python3
"""Compare the html widgets (leaflet maps) of two output folders.

Usage: python tests/compare_html_widgets.py <reference_folder> <headless_folder> <report.csv>

htmlwidgets gives each map a random id (htmlwidget-<20 hex>). It is replaced by a fixed
string, then the files are compared byte by byte:
  IDENTICAL: same bytes / EQUAL: same after the id replacement / DIFFERENT / MISSING / EXTRA
"""
import re, sys, csv
from pathlib import Path
ref, hl, out = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
ID = re.compile(rb"htmlwidget-[0-9a-f]{20}")
rows = []
for f in sorted(ref.rglob("*.html")):
    rel = f.relative_to(ref); g = hl / rel
    if not g.exists():
        rows.append((str(rel), "MISSING", "")); continue
    a, b = f.read_bytes(), g.read_bytes()
    if a == b: rows.append((str(rel), "IDENTICAL", ""))
    elif ID.sub(b"htmlwidget-X", a) == ID.sub(b"htmlwidget-X", b):
        rows.append((str(rel), "EQUAL", "same after normalising the random htmlwidget id"))
    else: rows.append((str(rel), "DIFFERENT", f"{len(a)} vs {len(b)} bytes"))
for g in sorted(hl.rglob("*.html")):
    if not (ref / g.relative_to(hl)).exists(): rows.append((str(g.relative_to(hl)), "EXTRA", ""))
with open(out, "w", newline="") as fh:
    w = csv.writer(fh, quoting=csv.QUOTE_ALL); w.writerow(["file", "status", "details"]); w.writerows(rows)
from collections import Counter
print(dict(Counter(r[1] for r in rows)))
