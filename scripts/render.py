#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
render.py — run one gallery chart against the user's data.

    render.py --chart basic-volcano --input data.xlsx
    render.py --chart basic-volcano --input data.xlsx --outdir runs/try1
    render.py --chart basic-volcano --input -            # pasted table
    render.py --list-outputs --chart basic-volcano       # what it writes

What happens:

    1. a work directory is created
    2. the chart's code.R is copied in
    3. the chart's own sample data files are copied in, so auxiliary files it
       expects (a group.txt, a map .json) are present
    4. the user's table is written over the chart's primary input file
    5. code.R runs through .venv/Rscript.cmd, with the work directory as cwd
    6. every figure the run produced is copied to <outdir>/figures with stable
       names, and the paths are printed as JSON

Step 3 is deliberate: charts frequently read a second file the user has not
supplied. Seeding the sample keeps the run from dying on a missing path while
the agent works out what the user's equivalent should be. The report flags when
a run used sample data rather than the user's.

Exit codes: 0 ok, 1 the R script failed, 2 bad usage.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
GALLERY = os.path.join(ROOT, "gallery")
# The launcher differs by platform: Windows gets a .cmd that has to be invoked
# through cmd.exe, POSIX an executable .sh. Building the command with a
# hard-coded "cmd /c ... Rscript.cmd" makes the whole gallery unusable on a
# Linux or macOS host.
IS_WIN = os.name == "nt"
VENV_RSCRIPT = os.path.join(ROOT, ".venv",
                            "Rscript.cmd" if IS_WIN else "Rscript.sh")
DRIVER = os.path.join(HERE, "run_chart.R")
INDEX = os.path.join(ROOT, "index.json")

FIG_EXT = (".pdf", ".png", ".jpg", ".jpeg", ".tiff", ".svg", ".eps")
DATA_EXT = (".txt", ".csv", ".tsv", ".xls", ".xlsx", ".json",
            ".fasta", ".fa", ".tree", ".nwk", ".graphml")


def load_entry(name):
    index = json.load(open(INDEX, encoding="utf-8"))
    for e in index["entries"]:
        if e["name"] == name:
            return e
    near = [e["name"] for e in index["entries"] if name in e["name"]]
    raise SystemExit("unknown chart: %s%s" % (
        name, ("\n  close matches: " + ", ".join(near[:8])) if near else ""))


def read_user_table(src):
    """Return (header, rows). Accepts a file path or '-' for stdin."""
    import gallery as G
    tables = G.load_input(src)
    label, header, rows, _fmt = tables[0]
    return header, rows


def write_table(path, header, rows, header_line=True):
    with open(path, "w", encoding="utf-8", newline="\n") as fh:
        if header_line:
            fh.write("\t".join(header) + "\n")
        for r in rows:
            fh.write("\t".join(str(c) for c in r) + "\n")


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--chart", required=True)
    ap.add_argument("--input", help="user data file, or - for stdin")
    ap.add_argument("--outdir", help="where to collect figures")
    ap.add_argument("--workdir", help="keep the staged run here instead of a temp dir")
    ap.add_argument("--width", type=float, default=8.0,
                    help="figure width in inches, used when the script opens no "
                         "device of its own (default 8)")
    ap.add_argument("--height", type=float, default=6.0,
                    help="figure height in inches for the same case (default 6)")
    ap.add_argument("--json", action="store_true")
    args = ap.parse_args()

    entry = load_entry(args.chart)
    src_dir = os.path.join(GALLERY, args.chart)
    if not os.path.isdir(src_dir):
        raise SystemExit("gallery folder missing for %s" % args.chart)

    stamp = time.strftime("%Y%m%d-%H%M%S")
    outdir = args.outdir or os.path.join(ROOT, "runs", "%s_%s" % (stamp, args.chart))
    workdir = args.workdir or os.path.join(outdir, "work")
    # Absolute from here on. The driver runs with its cwd set to the workdir,
    # so handing it a relative path makes it look for that path *inside* itself
    # and fail with "workdir does not exist".
    outdir = os.path.abspath(outdir)
    workdir = os.path.abspath(workdir)
    os.makedirs(workdir, exist_ok=True)
    figdir = os.path.join(outdir, "figures")
    os.makedirs(figdir, exist_ok=True)

    report = {
        "chart": args.chart,
        "outdir": os.path.abspath(outdir),
        "workdir": os.path.abspath(workdir),
        "expected_shape": entry["data_contract"]["shape"],
        "expected_inputs": entry["data_contract"].get("files", []),
        "warnings": [],
        "figures": [],
        "status": "pending",
    }

    # ---- 1. stage code and the chart's auxiliary files
    shutil.copy2(os.path.join(src_dir, "code.R"), os.path.join(workdir, "code.R"))

    sample_inputs = set(entry["data_contract"].get("files") or [])
    seeded = []
    for f in os.listdir(src_dir):
        p = os.path.join(src_dir, f)
        if not os.path.isfile(p) or f == "code.R" or f == "meta.json":
            continue
        low = f.lower()
        if low.endswith(FIG_EXT):
            continue          # reference renders, not inputs
        if low.endswith(DATA_EXT):
            shutil.copy2(p, os.path.join(workdir, f))
            seeded.append(f)

    # ---- 2. lay the user's data over the primary input
    if args.input:
        header, rows = read_user_table(args.input)

        # Only a tabular file can take the user's table. A chart may also read a
        # map GeoJSON, a FASTA or a tree; overwriting one of those with a TSV
        # would corrupt it, so they stay as the staged samples and are reported.
        TABULAR = (".txt", ".csv", ".tsv", ".tab", ".xls", ".xlsx")

        # Keep the declared order. It follows the order the reads appear in
        # code.R, so the first tabular entry is the primary dataset. Sorting
        # would reorder it — an expression matrix plus a clinical annotation
        # would get them the wrong way round, and the two would then disagree
        # on sample names.
        declared = entry["data_contract"].get("files") or []
        targets = [f for f in declared if f.lower().endswith(TABULAR)]
        # Charts whose reads could not be resolved fall back to the staged
        # files, in the order they were copied.
        if not targets:
            targets = [f for f in seeded if f.lower().endswith(TABULAR)]
        auxiliary = sorted(f for f in declared
                           if not f.lower().endswith(TABULAR))

        if not targets:
            if auxiliary:
                report["warnings"].append(
                    "this chart's inputs are non-tabular (%s) — it cannot take "
                    "your table as-is; it needs a matching file of that kind"
                    % ", ".join(auxiliary))
            else:
                report["warnings"].append(
                    "this chart reads no data file — its code uses an R built-in "
                    "dataset and must be adapted before it can plot your data")
        else:
            primary = targets[0]
            expect_cols = []
            for d in entry["data_contract"].get("detail", []):
                if d.get("file") == primary and d.get("columns"):
                    expect_cols = d["columns"]
                    break
            write_table(os.path.join(workdir, primary), header, rows)
            report["wrote"] = primary
            report["columns_supplied"] = header
            if expect_cols:
                report["columns_expected"] = expect_cols
                # Warn only when the names share nothing. meta.json records at
                # most the first 14 sample columns, so an exact comparison is
                # always unequal for a wide table.
                recorded = {c.strip().lower() for c in expect_cols}
                supplied = {c.strip().lower() for c in header}
                if not (recorded & supplied):
                    report["warnings"].append(
                        "column names share nothing with the sample (%s). The "
                        "script selects columns by name, so code.R needs editing."
                        % ", ".join(expect_cols[:6]))
            if len(targets) > 1:
                report["warnings"].append(
                    "chart also reads %s — the sample copies were staged. These "
                    "files must agree with yours on sample or feature names, "
                    "otherwise the join inside code.R returns nothing."
                    % ", ".join(targets[1:]))
            if auxiliary:
                report["warnings"].append(
                    "non-tabular inputs left as samples: %s"
                    % ", ".join(auxiliary))
        if seeded:
            report["seeded_sample_files"] = seeded

    # ---- 3. run
    if not os.path.isfile(VENV_RSCRIPT):
        raise SystemExit(
            "R environment not built: %s\n"
            "  build it with: python env/setup_env.py --tier core" % VENV_RSCRIPT)

    before = {f for f in os.listdir(workdir) if f.lower().endswith(FIG_EXT)}
    if IS_WIN:
        cmd = ["cmd", "/c", VENV_RSCRIPT, DRIVER, workdir, "code.R",
               "%.2f" % args.width, "%.2f" % args.height, "figure.pdf"]
    else:
        # The .sh launcher is executed directly; it is chmod +x on creation, but
        # a checkout from git or a zip copy can lose that bit.
        if not os.access(VENV_RSCRIPT, os.X_OK):
            try:
                os.chmod(VENV_RSCRIPT, 0o755)
            except OSError:
                pass
        cmd = [VENV_RSCRIPT, DRIVER, workdir, "code.R",
               "%.2f" % args.width, "%.2f" % args.height, "figure.pdf"]
    t0 = time.time()
    proc = subprocess.run(cmd, capture_output=True, text=True,
                          encoding="utf-8", errors="replace", cwd=workdir)
    report["seconds"] = round(time.time() - t0, 1)
    report["returncode"] = proc.returncode
    tail = (proc.stderr or "").strip().splitlines()
    if tail:
        report["stderr_tail"] = tail[-14:]
    if proc.stdout and proc.stdout.strip():
        report["stdout_tail"] = proc.stdout.strip().splitlines()[-6:]

    after = {f for f in os.listdir(workdir) if f.lower().endswith(FIG_EXT)}
    produced = sorted(after - before) or sorted(after)

    # ---- 4. collect figures
    for i, f in enumerate(produced, 1):
        ext = os.path.splitext(f)[1].lower()
        stem = re.sub(r"[^A-Za-z0-9._-]+", "_", os.path.splitext(f)[0])[:40]
        dst = os.path.join(figdir, "%s%s" % (stem or ("figure_%d" % i), ext))
        shutil.copy2(os.path.join(workdir, f), dst)
        report["figures"].append(os.path.abspath(dst))

    if proc.returncode != 0:
        report["status"] = "failed"
    elif report["figures"]:
        report["status"] = "ok"
    else:
        report["status"] = "no-figure"
        report["warnings"].append(
            "the script finished without writing a figure — check that it does "
            "not draw to the screen only")

    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print("chart   : %s" % args.chart)
        print("status  : %s  (%.1fs, exit %s)"
              % (report["status"], report.get("seconds", 0), proc.returncode))
        if report.get("wrote"):
            print("data    : %s  <- user table" % report["wrote"])
        for f in report["figures"]:
            print("figure  : %s" % f)
        for w in report["warnings"]:
            print("warn    : %s" % w)
        if proc.returncode != 0:
            print("\n--- R output ---")
            for ln in report.get("stderr_tail", []):
                print("  %s" % ln)
            print("\nworkdir kept at %s" % report["workdir"])

    return 0 if report["status"] == "ok" else 1


if __name__ == "__main__":
    sys.exit(main())
