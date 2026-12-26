"""Extend the CHE test subset of the Clymene o-files with contracts holding Seveso 2 sites.

Lines are only filtered from the real o-files (format untouched, nothing generated).
Selected contracts = contracts of the base subset + n_extra random contracts (seed) that
have at least one geocoded site with a Seveso 2 occupancy (GRM_TE_CF_INDUSTRIAL == 2 in
CLYMENE_REFERENCE_TABLES.xlsx, sheet OCCUPANCY) and B+C+I value >= min_value, and at most
max_sites sites.

Usage: python3 subset_ofiles_industrial.py <full_ofiles> <base_subset_ofiles> <dst> <n_extra> <seed> [min_value] [max_sites]
"""
import random, sys, pathlib
from collections import Counter

src, base, dst = (pathlib.Path(a) for a in sys.argv[1:4])
n_extra, seed = int(sys.argv[4]), int(sys.argv[5])
min_value = float(sys.argv[6]) if len(sys.argv) > 6 else 1e7
max_sites = int(sys.argv[7]) if len(sys.argv) > 7 else 200
SEVESO2 = {b"20", b"121", b"88", b"89", b"96", b"98", b"101", b"102", b"71", b"72",
           b"25", b"28", b"32", b"33", b"108", b"62", b"78", b"79"}
dst.mkdir(parents=True, exist_ok=False)

def header(f):
    with open(f, encoding="utf-8-sig") as h:
        return h.readline().rstrip("\r\n").split(";")

def filter_file(name, col, keep):
    f = src / name; i = header(f).index(col); n = 0
    with open(f, "rb") as fin, open(dst / name, "wb") as fout:
        fout.write(fin.readline())
        for line in fin:
            if line.split(b";")[i].strip() in keep:
                fout.write(line); n += 1
    print(f"{name}: {n} lines")

def column(f, col):
    i = header(f).index(col)
    with open(f, "rb") as h:
        h.readline()
        return {line.split(b";")[i].strip() for line in h}

contracts = column(base / "output.FILE_CONTRACT.txt", "Id")
print("base contracts:", len(contracts))

site = src / "output.FILE_SITE.txt"; cols = header(site)
iC, iO, iLat = cols.index("ContractId"), cols.index("OccupancyTypeId"), cols.index("Latitude")
iV = [cols.index(c) for c in ("BValue", "CValue", "IValue")]
n_sites, cand = Counter(), set()
with open(site, "rb") as fin:
    fin.readline()
    for line in fin:
        p = line.split(b";"); n_sites[p[iC]] += 1
        if p[iO] in SEVESO2 and p[iLat].strip():
            if sum(float(p[k]) for k in iV if p[k].strip()) >= min_value:
                cand.add(p[iC])
cand = sorted(c for c in cand if n_sites[c] <= max_sites and c not in contracts)
print("candidate Seveso 2 contracts:", len(cand))
random.seed(seed)
contracts |= set(random.sample(cand, min(n_extra, len(cand))))
print("selected contracts:", len(contracts))

filter_file("output.FILE_CONTRACT.txt", "Id", contracts)
filter_file("output.FILE_LAYER.txt", "ContractId", contracts)
layers = column(dst / "output.FILE_LAYER.txt", "Id")
filter_file("output.FILE_LAYER_COVERED_PERIL.txt", "LayerId", layers)
filter_file("output.FILE_LAYER_CONSTRAINT.txt", "LayerId", layers)
filter_file("output.FILE_SITE.txt", "ContractId", contracts)
sites = column(dst / "output.FILE_SITE.txt", "Id")
filter_file("output.FILE_SITE_CONSTRAINT.txt", "SiteId", sites)
for small in ["output.FILE_CONTRACT_SITE_CONSTRAINT.txt", "output.FILE_LAYER_FACULTATIVE.txt",
              "output.FILE_LAYER_SITE_CONSTRAINT.txt", "output.FILE_LAYER_SITE_EXCLUSION.txt",
              "output.FILE_SITE_FACULTATIVE.txt"]:
    (dst / small).write_bytes((src / small).read_bytes())
