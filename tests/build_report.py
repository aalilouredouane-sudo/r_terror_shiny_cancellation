#!/usr/bin/env python3
"""Builds the test report from one or more campaigns of tests/run_cases.py.

Usage: python tests/build_report.py <campaign folder> [<campaign folder> ...]

When a case was run in several campaigns, the last campaign given wins.

Writes, in tests/evidence/:
  TEST_REPORT.md         the report: summary, then every case (objective, source, expected,
                         result, evidence)
  test_results.xlsx      the same in a workbook (sheets Summary, Cases, Files)
  cases/<ID>_files.csv   the file-by-file comparison of each parity case
  cases/<ID>_html.csv    the html map comparison of each parity case
  campaigns.csv          the campaigns used, with their date
"""
import csv
import datetime
import shutil
import sys
from collections import Counter, OrderedDict
from pathlib import Path

from openpyxl import Workbook
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter

TESTS = Path(__file__).resolve().parent
EVIDENCE = TESTS / "evidence"

GROUPS = OrderedDict([
    ("IMP", "Step 1 - Import"), ("ELT", "Step 2 - ELT"), ("YLT", "Step 3 - YELT"),
    ("SUP", "Step 3 - Supplementation"), ("VIS", "Data visualisation"),
    ("PAR", "Parameter checks (command line only)"), ("TPL", "Parameter templates"),
])
MODES = {"parity": "command line vs Shiny", "hl_error": "command line only, must stop", "hl_ok": "command line only, must succeed"}


def read_csv(path):
    with open(path, newline="") as fh:
        return list(csv.DictReader(fh))


def main():
    campaigns = [Path(p).resolve() for p in sys.argv[1:]]
    if not campaigns:
        sys.exit(__doc__)
    catalogue = read_csv(TESTS / "catalogue.csv")
    results, origin = {}, {}
    for camp in campaigns:
        for r in read_csv(camp / "results.csv"):
            results[r["id"]] = r
            origin[r["id"]] = camp
    out_cases = EVIDENCE / "cases"
    out_cases.mkdir(parents=True, exist_ok=True)
    for f in out_cases.glob("*.csv"):
        f.unlink()
    for cid, camp in origin.items():
        for kind in ("files", "html"):
            src = camp / cid / f"compare_{kind}.csv"
            if src.exists():
                shutil.copy(src, out_cases / f"{cid}_{kind}.csv")

    rows = []
    for c in catalogue:
        r = results.get(c["id"])
        rows.append((c, r))
    n_run = sum(r is not None for _, r in rows)
    verdicts = Counter((r["verdict"] if r else "NOT RUN") for _, r in rows)

    # ------------------------------------------------------------ markdown --
    md = []
    md.append("# Test report - command line TC tool vs original Shiny tool\n")
    md.append(f"Generated on {datetime.date.today().isoformat()} by `tests/build_report.py` from "
              f"{len(campaigns)} campaign(s): " + ", ".join(f"`{c.name}`" for c in campaigns) + ".\n")
    md.append("## What is proven\n")
    md.append("Each **parity** case runs the same parameter file through the command line runner and through "
              "the original Shiny server (`tests/run_shiny_reference.R`, which clicks the Shiny buttons with "
              "`shiny::testServer`). A case passes when both runs end the same way (success, or the same "
              "error message) and every output file is identical (same bytes) or equal (same content: csv "
              "and xlsx cells, RData objects, html maps after removing their random id). Images and the "
              "run-time-stamped supplementation file are not compared byte for byte.\n")
    md.append("The **command line only** cases check what Shiny did not have: the parameter file checks "
              "(a wrong parameter stops the run before anything is written) and the custom mapping pass 1.\n")
    md.append("Every case has an objective, a source (code, user guide or known issue) and an expected "
              "result written before the run (`tests/cases.py`). When a case revealed a stop that both "
              "tools share, its expected result was then set to that stop and the issue added to "
              "`KNOWN_ISSUES.md` (the case cites its ID). The inputs are FAKE except the Clymene "
              "o-files (filtered real lines); see `o_r_terrorism_shiny_deletion/inputs/README.md` and "
              "`tests/generators/make_case_inputs.py`.\n")
    md.append("Some known issues needed a measure beyond the file comparison (how much is lost, how many "
              "sites are affected). These measures, with the script that gives them, are in `proofs/`.\n")
    md.append("## Summary\n")
    md.append(f"| Cases in the catalogue | Run | PASS | FAIL | Not run |\n|---|---|---|---|---|\n"
              f"| {len(catalogue)} | {n_run} | {verdicts.get('PASS', 0)} | {verdicts.get('FAIL', 0)} | {verdicts.get('NOT RUN', 0)} |\n")
    md.append("| Group | Cases | PASS | FAIL | Not run |\n|---|---|---|---|---|")
    for g, label in GROUPS.items():
        sub = [(c, r) for c, r in rows if c["group"] == g]
        v = Counter((r["verdict"] if r else "NOT RUN") for _, r in sub)
        md.append(f"| {label} | {len(sub)} | {v.get('PASS', 0)} | {v.get('FAIL', 0)} | {v.get('NOT RUN', 0)} |")
    md.append("")
    tot = Counter()
    for _, r in rows:
        if r and r["mode"] == "parity":
            for k in ("files_identical", "files_equal", "files_skipped", "html_identical", "html_equal"):
                tot[k] += int(r[k] or 0)
    md.append(f"Files compared in the parity cases: {tot['files_identical']} identical, {tot['files_equal']} equal, "
              f"{tot['files_skipped']} images not compared; html maps: {tot['html_identical']} identical, "
              f"{tot['html_equal']} equal.\n")
    fails = [(c, r) for c, r in rows if r and r["verdict"] != "PASS"]
    if fails:
        md.append("### Cases that fail\n")
        for c, r in fails:
            md.append(f"- **{c['id']}** {c['title']}: {explain(r)}")
        md.append("")
    notrun = [c for c, r in rows if r is None]
    if notrun:
        md.append("### Cases not run\n")
        md.append(", ".join(c["id"] for c in notrun) + ("  (ELT cases: run at night with `--night`)" if all(c["night"] == "yes" for c in notrun) else ""))
        md.append("")

    md.append("## Cases\n")
    md.append("Columns: **Expected** is the expected result (see above); **Result** is what the run gave; "
              "**Evidence** gives the counts of the file comparison (`cases/<ID>_files.csv`).\n")
    for g, label in GROUPS.items():
        sub = [(c, r) for c, r in rows if c["group"] == g]
        if not sub:
            continue
        md.append(f"### {label}\n")
        md.append("| ID | Case | Objective | Source | Expected | Mode | Verdict | Result | Evidence |")
        md.append("|---|---|---|---|---|---|---|---|---|")
        for c, r in sub:
            md.append("| " + " | ".join([c["id"], c["title"], c["objective"], c["source"], c["expected"],
                                         MODES[c["mode"]], (r["verdict"] if r else "not run"),
                                         result_text(c, r), evidence_text(c, r)]).replace("\n", " ") + " |")
        md.append("")
    md.append("## How to reproduce\n")
    md.append("See `tests/README.md`.\n")
    (EVIDENCE / "TEST_REPORT.md").write_text("\n".join(md))

    # ---------------------------------------------------------------- excel --
    wb = Workbook()
    ws = wb.active
    ws.title = "Summary"
    ws.append(["Test report - command line TC tool vs original Shiny tool"])
    ws["A1"].font = Font(bold=True, size=14)
    ws.append([f"Generated on {datetime.date.today().isoformat()} from " + ", ".join(c.name for c in campaigns)])
    ws.append([])
    ws.append(["Group", "Cases", "PASS", "FAIL", "Not run"])
    for g, label in GROUPS.items():
        sub = [(c, r) for c, r in rows if c["group"] == g]
        v = Counter((r["verdict"] if r else "NOT RUN") for _, r in sub)
        ws.append([label, len(sub), v.get("PASS", 0), v.get("FAIL", 0), v.get("NOT RUN", 0)])
    ws.append(["Total", len(catalogue), verdicts.get("PASS", 0), verdicts.get("FAIL", 0), verdicts.get("NOT RUN", 0)])
    for cell in ws[4]:
        cell.font = Font(bold=True)
    ws.column_dimensions["A"].width = 40

    ws = wb.create_sheet("Cases")
    head = ["ID", "Group", "Step", "Peril", "Case", "Objective", "Source", "Expected", "Mode", "Verdict", "Result",
            "Check (regex)", "Check found", "Identical", "Equal", "Images", "Extra", "Different / missing",
            "Html identical", "Html equal", "Command line error", "Shiny error", "Command line (s)", "Shiny (s)", "Notes", "Campaign"]
    ws.append(head)
    for c, r in rows:
        r = r or {}
        ws.append([c["id"], GROUPS[c["group"]], c["step"], c["peril"], c["title"], c["objective"], c["source"], c["expected"],
                   MODES[c["mode"]], r.get("verdict", "not run"), result_text(c, r or None), c["check"], r.get("check_found", ""),
                   num(r.get("files_identical")), num(r.get("files_equal")), num(r.get("files_skipped")), num(r.get("files_extra")),
                   num(r.get("files_bad")), num(r.get("html_identical")), num(r.get("html_equal")), r.get("hl_error", ""),
                   r.get("ref_error", ""), num(r.get("hl_seconds")), num(r.get("ref_seconds")), r.get("notes", ""),
                   origin[c["id"]].name if c["id"] in origin else ""])
    green, red = PatternFill("solid", fgColor="C6EFCE"), PatternFill("solid", fgColor="FFC7CE")
    for row in ws.iter_rows(min_row=2):
        v = row[9]
        v.fill = green if v.value == "PASS" else (red if v.value == "FAIL" else PatternFill())
    style_table(ws, [10, 22, 12, 12, 34, 40, 34, 34, 22, 9, 40, 22, 8, 9, 9, 8, 8, 10, 9, 9, 30, 30, 10, 10, 30, 18])

    ws = wb.create_sheet("Files")
    ws.append(["ID", "Kind", "File", "Status", "Details"])
    for c, r in rows:
        for kind in ("files", "html"):
            f = out_cases / f"{c['id']}_{kind}.csv"
            if f.exists():
                for x in read_csv(f):
                    ws.append([c["id"], kind, x["file"], x["status"], x.get("details", "")])
    style_table(ws, [10, 8, 90, 12, 60])
    wb.save(EVIDENCE / "test_results.xlsx")

    with open(EVIDENCE / "campaigns.csv", "w", newline="") as fh:
        w = csv.writer(fh, lineterminator="\n")
        w.writerow(["campaign", "cases"])
        for camp in campaigns:
            w.writerow([camp.name, sum(1 for v in origin.values() if v == camp)])
    print(f"{n_run} cases run, {verdicts.get('PASS', 0)} PASS, {verdicts.get('FAIL', 0)} FAIL -> {EVIDENCE}")


def num(v):
    try:
        return float(v) if "." in str(v) else int(v)
    except (TypeError, ValueError):
        return v or ""


def explain(r):
    parts = []
    if r["mode"] == "parity":
        if r["same_end"] == "no":
            parts.append(f"different end (command line: '{r['hl_error'] or 'success'}', Shiny: '{r['ref_error'] or 'success'}')")
        if r["files_bad"] not in ("", "0"):
            parts.append(f"{r['files_bad']} file(s) different or missing")
    if r["check"] and r["check_found"] == "no":
        parts.append(f"expected text '{r['check']}' not found")
    if r["mode"] == "hl_error" and r["hl_exit"] == "0":
        parts.append("the run did not stop")
    if r["notes"]:
        parts.append(r["notes"])
    return "; ".join(parts) or "see results.csv"


def result_text(c, r):
    if r is None:
        return ""
    if r["mode"] == "parity":
        if r["hl_error"] or r["ref_error"]:
            end = f"both stop: '{r['hl_error']}'" if r["same_end"] == "yes" else \
                f"command line: '{r['hl_error'] or 'success'}' / Shiny: '{r['ref_error'] or 'success'}'"
        else:
            end = "both succeed"
        return end + (f"; {r['notes']}" if r["notes"] else "")
    if r["mode"] == "hl_error":
        return f"stops: '{r['hl_error']}'" + ("" if r["check_found"] != "no" else " (expected text not found)")
    return "succeeds" + (f" ('{r['check']}' shown)" if r["check_found"] == "yes" else "")


def evidence_text(c, r):
    if r is None or r["mode"] != "parity":
        return ""
    s = f"{r['files_identical'] or 0} identical, {r['files_equal'] or 0} equal"
    if r["files_skipped"] not in ("", "0"):
        s += f", {r['files_skipped']} images"
    if r["html_identical"] not in ("", "0") or r["html_equal"] not in ("", "0"):
        s += f"; html {r['html_identical'] or 0} identical, {r['html_equal'] or 0} equal"
    if r["files_bad"] not in ("", "0"):
        s += f"; **{r['files_bad']} different/missing**"
    return s


def style_table(ws, widths):
    for cell in ws[1]:
        cell.font = Font(bold=True)
        cell.fill = PatternFill("solid", fgColor="D9E1F2")
    for i, w in enumerate(widths, 1):
        ws.column_dimensions[get_column_letter(i)].width = w
    for row in ws.iter_rows(min_row=2):
        for cell in row:
            cell.alignment = Alignment(wrap_text=True, vertical="top")
    ws.freeze_panes = "B2"
    ws.auto_filter.ref = ws.dimensions


if __name__ == "__main__":
    main()
