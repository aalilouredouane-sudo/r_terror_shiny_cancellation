#!/usr/bin/env python3
"""Runs the test cases of tests/catalogue.csv and records the evidence.

Usage:
  python tests/run_cases.py --inputs <test inputs> --outputs <campaigns folder> [options]

Options:
  --campaign NAME   campaign folder name (default: campaign_<date>_<time>); an existing
                    campaign is resumed: cases already PASS are not run again
  --ids A,B         only these cases (and what they need)
  --steps S,T       only these steps (import, elt, yelt, visualisation)
  --night           also run the ELT cases (long; skipped by default)
  --registry FILE   results.csv of an earlier campaign, to resolve {RUN:ID} of cases
                    not run in this campaign
  --r PATH          R executable (default: R). R 3.5.2 is the reference version.

Environment: R_LIBS and RSTUDIO_PANDOC are passed to R as they are.

For each case, in <campaign>/<ID>/:
  params_headless.csv, params_shiny.csv   the parameter files after token replacement
  headless/<run folder>, shiny/<run folder>
  headless_console.txt, shiny_console.txt
  compare_files.csv, compare_html.csv     file-by-file comparison (parity cases)
and one row in <campaign>/results.csv (written after each case).

The Shiny side runs the original server.R (tests/run_shiny_reference.R) from a copy of
this repository made once per campaign (<campaign>/reference_app). For import cases the
exposure folder is copied first: the original import writes into it.
"""
import argparse
import csv
import datetime
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
TESTS = TOOL / "tests"

# Errors of the original tool after its outputs are written, not part of the comparison:
# report_downsizing.R removes every global, then server.R reads AOC (KNOWN_ISSUES YELT-05).
REF_IGNORED_ERRORS = [r"object 'AOC' not found"]

# Original code of the tool (unmodified) and the model files the command line version changed
# for a reason other than the convergence seeds (see README.md).
ORIGINAL_COMMIT = "d910101"
REFERENCE_ORIGINAL_FILES = ["icd/1 - load_exposure_data_1.R", "icd/1 - load_mapped_data.R"]

RESULT_COLS = ["id", "verdict", "mode", "step", "title", "hl_exit", "hl_error", "ref_exit", "ref_error",
               "same_end", "files_identical", "files_equal", "files_skipped", "files_extra", "files_bad",
               "html_identical", "html_equal", "html_bad", "check", "check_found", "hl_seconds", "ref_seconds",
               "hl_run", "ref_run", "notes"]


def read_csv(path):
    with open(path, newline="") as fh:
        return list(csv.DictReader(fh))


def write_params(path, rows):
    with open(path, "w", newline="") as fh:
        csv.writer(fh, lineterminator="\n").writerows(rows)


def error_message(text, ignored=()):
    """Message of the first R error of a console output ('' if none)."""
    lines = text.splitlines()
    for i, line in enumerate(lines):
        line = line.strip()
        if not line.startswith(("Error", "Warning: Error")):
            continue
        if line.endswith(":") and i + 1 < len(lines):      # R puts a long message on the next line
            msg = lines[i + 1].strip()
        else:
            m = re.match(r"^(?:Warning: )?Error(?: in .*?)? ?: (.*)$", line)
            if not m:
                continue
            msg = m.group(1).strip()
        if msg:
            if any(re.search(p, msg) for p in ignored):
                continue
            return msg
    return ""


def new_subfolders(root, before):
    return sorted(p for p in root.iterdir() if p.is_dir() and p.name not in before) if root.exists() else []


class Runner:
    def __init__(self, args):
        self.inputs = Path(args.inputs).resolve()
        self.r = args.r
        self.campaign = Path(args.outputs).resolve() / (args.campaign or datetime.datetime.now().strftime("campaign_%Y%m%d_%H%M%S"))
        self.campaign.mkdir(parents=True, exist_ok=True)
        self.results_file = self.campaign / "results.csv"
        self.results = {r["id"]: r for r in read_csv(self.results_file)} if self.results_file.exists() else {}
        self.registry = {r["id"]: r for r in read_csv(args.registry)} if args.registry else {}
        self.env = dict(os.environ)
        self.ref_app = None

    # ------------------------------------------------------------- tokens ----
    def run_folder(self, case_id):
        for src in (self.results, self.registry):
            if case_id in src and src[case_id]["hl_run"]:
                return src[case_id]["hl_run"]
        raise SystemExit(f"{{RUN:{case_id}}} unknown: run {case_id} first or give --registry")

    def resolve(self, value, out):
        value = value.replace("{IN}", str(self.inputs)).replace("{OUT}", str(out)).replace("{TOOL}", str(TOOL))
        return re.sub(r"\{RUN:([A-Z]+-\d+)\}", lambda m: self.run_folder(m.group(1)), value)

    # --------------------------------------------------------------- runs ----
    def reference_app(self):
        """Copy of the repository for the Shiny side, with the ORIGINAL import scripts.

        The command line version changes two import scripts so that nothing is written
        into the input folder (REFERENCE_ORIGINAL_FILES). The Shiny reference runs them as
        they were in the original commit; the other model files are the same on both sides
        (the convergence seeds are disabled in both)."""
        if self.ref_app is None:
            self.ref_app = self.campaign / "reference_app"
            if not self.ref_app.exists():
                shutil.copytree(TOOL, self.ref_app, ignore=shutil.ignore_patterns(".git", "tests", "__pycache__"))
                for f in REFERENCE_ORIGINAL_FILES:
                    blob = subprocess.run(["git", "-C", str(TOOL), "show", f"{ORIGINAL_COMMIT}:{f}"],
                                          capture_output=True, check=True).stdout
                    (self.ref_app / f).write_bytes(blob)
        return self.ref_app

    def run_r(self, script, args, console, cwd):
        t0 = time.time()
        with open(console, "w") as fh:
            p = subprocess.run([self.r, "--vanilla", "--slave", "-f", str(script), "--args", *args],
                               stdout=fh, stderr=subprocess.STDOUT, cwd=cwd, env=self.env)
        return p.returncode, round(time.time() - t0, 1)

    def compare(self, ref_run, hl_run, case_dir):
        files = case_dir / "compare_files.csv"
        html = case_dir / "compare_html.csv"
        with open(case_dir / "compare_console.txt", "w") as fh:
            subprocess.run([self.r, "--vanilla", "--slave", "-f", str(TESTS / "compare_outputs.R"), "--args",
                            str(ref_run), str(hl_run), str(files)], stdout=fh, stderr=subprocess.STDOUT, env=self.env)
            subprocess.run([sys.executable, str(TESTS / "compare_html_widgets.py"), str(ref_run), str(hl_run), str(html)],
                           stdout=fh, stderr=subprocess.STDOUT)
        return (read_csv(files) if files.exists() else []), (read_csv(html) if html.exists() else [])

    # --------------------------------------------------------------- case ----
    def run_case(self, c):
        cid, step = c["id"], c["step"]
        case_dir = (self.campaign / cid).resolve()
        if case_dir.exists():
            # a case is always run from scratch; only a case folder of this campaign is removed
            if case_dir.parent != self.campaign or not re.fullmatch(r"[A-Z]{3}-\d{2}", case_dir.name):
                raise SystemExit(f"refused to remove {case_dir}")
            shutil.rmtree(case_dir)
        case_dir.mkdir()
        params = list(csv.reader(open(TESTS / "cases" / f"{cid}.csv", newline="")))
        res = dict.fromkeys(RESULT_COLS, "")
        res.update(id=cid, mode=c["mode"], step=step, title=c["title"], check=c["check"])
        notes = []

        # ---- command line side
        hl_root = case_dir / "headless"
        hl_root.mkdir()
        hl_params = [params[0]] + [[k, self.resolve(v, hl_root)] for k, v in params[1:]]
        hl_run = None
        for row in hl_params[1:]:
            if row[0] == "import_output_folder" and row[1] and c["mode"] != "hl_error":
                # custom pass 2 writes into the pass-1 folder: work on a copy of it
                src = Path(row[1])
                hl_run = hl_root / src.name
                shutil.copytree(src, hl_run)
                row[1] = str(hl_run)
        write_params(case_dir / "params_headless.csv", hl_params)
        before = set()
        code, secs = self.run_r(TOOL / f"run_{step}.R", [str(case_dir / "params_headless.csv")],
                                case_dir / "headless_console.txt", cwd=str(case_dir))
        hl_text = (case_dir / "headless_console.txt").read_text(errors="replace")
        if hl_run is None:
            created = new_subfolders(hl_root, before)
            hl_run = created[0] if created else None
        if hl_run is not None:
            for log in hl_run.glob("headless_*_log.txt"):
                hl_text += "\n" + log.read_text(errors="replace")
        res.update(hl_exit=code, hl_seconds=secs, hl_error=error_message(hl_text), hl_run=str(hl_run or ""))
        found = bool(re.search(c["check"], hl_text)) if c["check"] else True
        res["check_found"] = "yes" if (c["check"] and found) else ("no" if c["check"] else "")

        if c["mode"] == "hl_error":
            ok = code != 0 and found and hl_run is None
            if hl_run is not None:
                notes.append("an output folder was created")
            res["verdict"] = "PASS" if ok else "FAIL"
        elif c["mode"] == "hl_ok":
            res["verdict"] = "PASS" if (code == 0 and found) else "FAIL"
        else:
            # ---- Shiny side
            app = self.reference_app()
            ref_root = case_dir / "shiny"
            ref_root.mkdir()
            ref_params = [params[0]] + [[k, self.resolve(v, ref_root)] for k, v in params[1:]]
            ref_params = [r for r in ref_params if r[0] != "import_output_folder"]
            if step == "import":
                for row in ref_params[1:]:
                    if row[0] == "exposure_folder":
                        copy = case_dir / "shiny_exposure_copy"
                        shutil.copytree(row[1], copy)
                        row[1] = str(copy)
            write_params(case_dir / "params_shiny.csv", ref_params)
            rcode, rsecs = self.run_r(TESTS / "run_shiny_reference.R", [step, str(case_dir / "params_shiny.csv"), str(app)],
                                      case_dir / "shiny_console.txt", cwd=str(app))
            ref_text = (case_dir / "shiny_console.txt").read_text(errors="replace")
            ref_created = new_subfolders(ref_root, set())
            ref_run = ref_created[0] if ref_created else None
            ref_err = error_message(ref_text, REF_IGNORED_ERRORS)
            res.update(ref_exit=rcode, ref_seconds=rsecs, ref_error=ref_err, ref_run=str(ref_run or ""))
            hl_ok, ref_ok = res["hl_error"] == "", ref_err == ""
            same_end = (hl_ok and ref_ok) or (not hl_ok and not ref_ok and res["hl_error"] == ref_err)
            res["same_end"] = "yes" if same_end else "no"
            bad = []
            if ref_run is not None and hl_run is not None:
                files, html = self.compare(ref_run, hl_run, case_dir)
                count = lambda rows, s: sum(r["status"] == s for r in rows)
                allowed = re.compile(c["allowed"]) if c["allowed"] else None
                bad = [r for r in files + html if r["status"] in ("DIFFERENT", "MISSING")
                       and not (allowed and allowed.search(r["file"]))]
                extra_html = [r for r in html if r["status"] == "EXTRA"]
                res.update(files_identical=count(files, "IDENTICAL"), files_equal=count(files, "EQUAL"),
                           files_skipped=count(files, "SKIPPED"), files_extra=count(files, "EXTRA"),
                           files_bad=len(bad), html_identical=count(html, "IDENTICAL"), html_equal=count(html, "EQUAL"),
                           html_bad=sum(r in bad for r in html))
                n_allowed = sum(r["status"] in ("DIFFERENT", "MISSING") for r in files + html) - len(bad)
                if n_allowed:
                    notes.append(f"{n_allowed} file(s) differ only by the run time in their name or content (allowed)")
                if extra_html:
                    notes.append(f"{len(extra_html)} html only in the command line run")
            elif (ref_run is None) != (hl_run is None):
                notes.append("only one side created an output folder")
                bad = ["folder"]
            res["verdict"] = "PASS" if (same_end and not bad and found) else "FAIL"
        res["notes"] = "; ".join(notes)
        self.results[cid] = res
        self.save()
        return res

    def save(self):
        with open(self.results_file, "w", newline="") as fh:
            w = csv.DictWriter(fh, fieldnames=RESULT_COLS, lineterminator="\n")
            w.writeheader()
            for r in self.results.values():
                w.writerow({k: r.get(k, "") for k in RESULT_COLS})


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--inputs", required=True)
    ap.add_argument("--outputs", required=True)
    ap.add_argument("--campaign")
    ap.add_argument("--ids")
    ap.add_argument("--steps")
    ap.add_argument("--night", action="store_true")
    ap.add_argument("--registry")
    ap.add_argument("--r", default="R")
    args = ap.parse_args()

    # The tool runs on R 3.5.2: with another R both sides fail on package
    # loading in the same way, which would count as a false PASS.
    version = subprocess.run([args.r, "--version"], capture_output=True, text=True).stdout
    if not re.search(r"R version 3\.5\.", version):
        sys.exit(f"--r must point to R 3.5.x, got: {version.splitlines()[0] if version else args.r}")

    cases = read_csv(TESTS / "catalogue.csv")
    by_id = {c["id"]: c for c in cases}
    wanted = [c for c in cases if (args.night or c["night"] == "no")]
    if args.steps:
        wanted = [c for c in wanted if c["step"] in args.steps.split(",")]
    if args.ids:
        ids = set(args.ids.split(","))
        wanted = [c for c in cases if c["id"] in ids]
    # cases needed by the selection come first
    order, seen = [], set()

    def add(c):
        if c["id"] in seen:
            return
        if c["needs"]:
            add(by_id[c["needs"]])
        seen.add(c["id"])
        order.append(c)
    for c in wanted:
        add(c)

    runner = Runner(args)
    if args.registry:
        order = [c for c in order if c in wanted or c["id"] not in runner.registry]
    print(f"Campaign: {runner.campaign} ({len(order)} cases)")
    for c in order:
        prev = runner.results.get(c["id"])
        if prev and prev["verdict"] == "PASS":
            print(f"  {c['id']:8s} PASS (already run)")
            continue
        t0 = time.time()
        r = runner.run_case(c)
        print(f"  {c['id']:8s} {r['verdict']:4s} {time.time() - t0:7.1f} s  {c['title']}"
              + (f"  [{r['hl_error'] or r['ref_error']}]" if (r['hl_error'] or r['ref_error']) else ""), flush=True)
    n = sum(r["verdict"] == "PASS" for r in runner.results.values())
    print(f"{n} / {len(runner.results)} PASS. Results: {runner.results_file}")


if __name__ == "__main__":
    main()
