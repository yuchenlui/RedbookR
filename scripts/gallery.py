#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
gallery.py — read a user's table, work out what it is, and say which gallery
charts can render it.

    gallery.py detect --input data.xlsx
    gallery.py match  --input data.xlsx -n 8
    gallery.py match  --input -            # table pasted on stdin
    gallery.py show   --name basic-volcano
    gallery.py list   [--shape long]

Input may be an .xlsx/.xlsm, .csv, .tsv, .txt, or a pasted table on stdin. The
first row is treated as the header.

Matching is deliberately explainable: every candidate comes with the reasons it
scored, so the caller can show the user why a chart was suggested instead of
presenting an unexplained list.
"""
from __future__ import annotations

import argparse
import io
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
INDEX = os.path.join(ROOT, "index.json")


# --------------------------------------------------------------------------
# Reading input
# --------------------------------------------------------------------------
def read_bytes_table(text):
    lines = [ln for ln in text.splitlines() if ln.strip()]
    if not lines:
        return None
    delim = "\t" if "\t" in lines[0] else ("," if "," in lines[0] else None)
    split = (lambda s: s.split(delim)) if delim else (lambda s: s.split())
    header = [h.strip().strip('"') for h in split(lines[0])]
    rows = []
    for ln in lines[1:]:
        r = split(ln)
        if len(r) >= 2:
            rows.append([c.strip().strip('"') for c in r])
    return header, rows, ("tab" if delim == "\t" else "comma" if delim else "space")


def read_excel(path):
    try:
        import openpyxl
    except ImportError:
        raise SystemExit(
            "openpyxl is required to read .xlsx files.\n"
            "  pip install openpyxl\n"
            "or export the sheet to CSV and pass that instead.")
    wb = openpyxl.load_workbook(path, read_only=True, data_only=True)
    out = []
    for sheet in wb.sheetnames:
        ws = wb[sheet]
        rows = []
        for i, row in enumerate(ws.iter_rows(values_only=True)):
            if i > 20000:
                break
            rows.append(["" if c is None else str(c) for c in row])
        rows = [r for r in rows if any(c.strip() for c in r)]
        if len(rows) >= 2:
            out.append((sheet, rows[0], rows[1:]))
    wb.close()
    return out


def load_input(src):
    """Return a list of (label, header, rows, fmt)."""
    if src == "-":
        text = sys.stdin.read()
        t = read_bytes_table(text)
        if not t:
            raise SystemExit("no table found on stdin")
        return [("stdin", t[0], t[1], t[2])]

    if not os.path.isfile(src):
        raise SystemExit("input not found: %s" % src)

    ext = os.path.splitext(src)[1].lower()
    if ext in (".xlsx", ".xlsm"):
        sheets = read_excel(src)
        if not sheets:
            raise SystemExit("no data rows in %s" % src)
        return [(sh, hd, rw, "excel") for sh, hd, rw in sheets]
    if ext == ".xls":
        raise SystemExit(
            "legacy .xls is not supported by openpyxl.\n"
            "Open it in Excel/WPS and save as .xlsx or .csv first.")
    if ext in (".csv", ".tsv", ".txt", ".tab"):
        for enc in ("utf-8-sig", "utf-8", "gbk", "latin-1"):
            try:
                with open(src, encoding=enc) as fh:
                    t = read_bytes_table(fh.read())
                break
            except (UnicodeDecodeError, LookupError):
                continue
        else:
            raise SystemExit("could not decode %s" % src)
        if not t:
            raise SystemExit("no table found in %s" % src)
        return [(os.path.basename(src), t[0], t[1], t[2])]
    raise SystemExit("unsupported file type: %s" % ext)


# --------------------------------------------------------------------------
# Inferring what the table is
# --------------------------------------------------------------------------
def is_number(s):
    try:
        float(str(s).replace(",", "").replace("%", ""))
        return True
    except (TypeError, ValueError):
        return False


def col_types(header, rows):
    types = []
    for i in range(len(header)):
        vals = [r[i] for r in rows if i < len(r) and str(r[i]).strip()]
        if not vals:
            types.append("empty")
        else:
            n = sum(1 for v in vals if is_number(v))
            types.append("numeric" if n >= max(1, int(0.8 * len(vals))) else "text")
    return types


SEMANTIC = {
    "survival_time":   ("time", "futime", "os_time", "survtime", "months", "days",
                        "followup", "follow_up"),
    "survival_status": ("fustat", "status", "event", "vital", "dead", "censored"),
    "fold_change":     ("logfc", "log2fc", "log2foldchange", "foldchange",
                        "fold_change", "fc", "diff"),
    "significance":    ("pvalue", "p_value", "pval", "p_val", "p.value", "fdr",
                        "padj", "adj_p", "adj.p", "qvalue", "q_value", "p"),
    "hazard":          ("hr", "hazard", "hazardratio", "or", "oddsratio",
                        "odds_ratio", "lci", "uci", "lower", "upper"),
    "enrich_term":     ("term", "pathway", "description", "ontology", "go_id",
                        "kegg", "reactome", "set"),
    "enrich_count":    ("count", "gene_count", "genes", "set_size", "num"),
    "gene_id":         ("gene", "symbol", "geneid", "gene_id", "id", "name",
                        "probe", "transcript"),
    "group":           ("group", "grp", "type", "class", "category", "treat",
                        "condition", "stage", "cluster", "subtype", "sample_group"),
    "value":           ("value", "expr", "expression", "abundance", "score",
                        "freq", "frequency", "percent", "ratio", "mean", "count",
                        "level", "size", "weight", "intensity", "speed"),
    "roc":             ("tpr", "fpr", "sensitivity", "specificity", "auc"),
    "correlation":     ("cor", "correlation", "r", "rho", "estimate"),
    "sample":          ("sample", "samples", "patient", "case", "subject", "run"),
}


def label_columns(header):
    """
    Map each column to the semantic role its name suggests.

    Hints are matched longest-first, and hints of one or two characters must
    equal the whole normalised name. Without both rules a bare "p" claims a
    column called "group" and a bare "r" claims "replicate" — which silently
    routes group-comparison data to the wrong chart family.
    """
    pairs = []
    for role, keys in SEMANTIC.items():
        for k in keys:
            nk = re.sub(r"[^a-z0-9]+", "", k.lower())
            if nk:
                pairs.append((role, nk))
    pairs.sort(key=lambda rk: -len(rk[1]))

    out = []
    for h in header:
        low = re.sub(r"[^a-z0-9]+", "", h.lower())
        hit = None
        for role, k in pairs:
            if len(k) <= 2:
                if low == k:              # short hints match the whole name only
                    hit = role
                    break
            elif k in low:
                hit = role
                break
        out.append(hit or "other")
    return out


def infer(header, rows):
    types = col_types(header, rows)
    roles = label_columns(header)
    n_text = sum(1 for t in types if t == "text")
    n_num = sum(1 for t in types if t == "numeric")
    ncol = len(header)

    # Repetition in the first column separates category lists from identifier
    # lists — the two things a two-column table can be.
    first = [str(r[0]).strip() for r in rows if r and str(r[0]).strip()]
    first_repeats = len(first) > len(set(first))

    # Two columns split three ways; gallery/<chart>/meta.json records shapes by
    # the same rule, so matching compares like with like:
    #   repeats in col 1         -> long        (group categories + value)
    #   text + numeric           -> two-column  (identifier + measure)
    #   both text                -> two-column  (pairs, e.g. an edge list)
    if ncol == 2 and n_text >= 1 and n_num == 1 and first_repeats:
        shape = "long"
    elif ncol == 2 and (n_text == 2 or (n_text == 1 and n_num == 1)):
        shape = "two-column"
    elif types and types[0] == "text" and n_num >= 2 and n_text <= 1:
        shape = "matrix"
    elif n_text >= 1 and n_num >= 1 and ncol <= 4:
        shape = "long"
    elif n_num == ncol:
        shape = "numeric-matrix"
    else:
        shape = "table"

    roleset = set(roles)
    semantic = []
    if {"survival_time", "survival_status"} <= roleset:
        semantic.append("survival")
    if {"fold_change", "significance"} <= roleset:
        semantic.append("differential-expression")
    if "enrich_term" in roleset and "significance" in roleset:
        semantic.append("enrichment")
    if "hazard" in roleset:
        semantic.append("forest-ready")
    if "roc" in roleset:
        semantic.append("roc-ready")
    if "group" in roleset and "value" in roleset:
        semantic.append("group-comparison")
    if shape == "matrix":
        semantic.append("wide-matrix")

    return {
        "rows": len(rows),
        "cols": ncol,
        "columns": header,
        "column_types": types,
        "column_roles": roles,
        "shape": shape,
        "semantic": semantic,
        "text_cols": n_text,
        "numeric_cols": n_num,
    }


# --------------------------------------------------------------------------
# Matching against the gallery
# --------------------------------------------------------------------------
# Which chart families a semantic tag should steer towards.
SEMANTIC_TO_CHARTS = {
    "survival":                  (150, ("survival",)),
    "differential-expression":   (150, ("volcano",)),
    "enrichment":                (150, ("enrichment", "gsea", "go-", "kegg")),
    "forest-ready":              (120, ("forest",)),
    "roc-ready":                 (120, ("roc",)),
    "group-comparison":          (60,  ("boxplot", "violin", "barplot", "scatter")),
    "wide-matrix":               (60,  ("heatmap", "correlation", "circos")),
}

SHAPE_COMPAT = {
    ("two-column", "two-column"): 120,
    ("long", "long"): 120,
    ("matrix", "matrix"): 120,
    ("matrix", "numeric-matrix"): 60,
    ("numeric-matrix", "numeric-matrix"): 120,
    ("table", "table"): 100,
    ("long", "table"): 30,
    ("table", "long"): 30,
    ("matrix", "table"): 30,
    ("table", "matrix"): 30,
}


def score_entry(entry, schema):
    score, why = 0, []
    contract = entry.get("data_contract", {})
    cshape = contract.get("shape", "builtin")

    # Shape agreement is the strongest signal we have.
    key = (schema["shape"], cshape)
    if key in SHAPE_COMPAT:
        s = SHAPE_COMPAT[key]
        score += s
        if s >= 100:
            why.append("same layout (%s)" % cshape)
        else:
            why.append("related layout (%s vs %s)" % (schema["shape"], cshape))

    # A chart with no resolvable input cannot take the user's data as-is.
    if cshape in ("builtin", "undetected", "unknown"):
        score -= 40

    # Column-name agreement with the chart's own sample data.
    theirs = set()
    for d in contract.get("detail", []):
        for c in d.get("columns", []):
            theirs.add(re.sub(r"[^a-z0-9]+", "", str(c).lower()))
    if theirs:
        mine = [re.sub(r"[^a-z0-9]+", "", h.lower()) for h in schema["columns"]]
        overlap = sum(1 for h in mine if h and h in theirs)
        if overlap:
            score += 25 * overlap
            why.append("%d column name(s) already match" % overlap)

    # Semantic steering.
    for tag in schema["semantic"]:
        bonus, needles = SEMANTIC_TO_CHARTS.get(tag, (0, ()))
        if bonus and any(n in entry["name"] for n in needles):
            score += bonus
            why.append("fits %s" % tag)

    # Penalise charts that need an extra file the user did not provide.
    n_need = len(contract.get("files") or contract.get("shipped") or [])
    if n_need > 1:
        score -= 12 * (n_need - 1)
        why.append("needs %d input files" % n_need)

    return score, why


def cmd_detect(args):
    tables = load_input(args.input)
    out = []
    for label, header, rows, fmt in tables:
        s = infer(header, rows)
        s["source"] = label
        s["format"] = fmt
        out.append(s)
    if args.json:
        print(json.dumps(out, ensure_ascii=False, indent=2))
    else:
        for s in out:
            print("=== %s (%s) ===" % (s["source"], s["format"]))
            print("  rows          : %d" % s["rows"])
            print("  columns       : %d" % s["cols"])
            print("  shape         : %s" % s["shape"])
            print("  semantic      : %s" % (", ".join(s["semantic"]) or "-"))
            print("  column roles  :")
            for c, t, r in zip(s["columns"], s["column_types"], s["column_roles"]):
                print("      %-22s %-8s %s" % (c[:22], t, r))
            print()
    return 0


def cmd_match(args):
    index = json.load(open(INDEX, encoding="utf-8"))
    tables = load_input(args.input)
    results = []
    for label, header, rows, _fmt in tables:
        schema = infer(header, rows)
        scored = []
        for e in index["entries"]:
            sc, why = score_entry(e, schema)
            if sc > 0:
                scored.append((sc, e, why))
        scored.sort(key=lambda x: -x[0])
        results.append((label, schema, scored[: args.n]))

    if args.json:
        payload = [{
            "source": label,
            "schema": schema,
            "candidates": [
                {"name": e["name"], "score": sc, "reasons": why,
                 "inputs": e["data_contract"].get("files") or [],
                 "shape": e["data_contract"]["shape"]}
                for sc, e, why in scored],
        } for label, schema, scored in results]
        print(json.dumps(payload, ensure_ascii=False, indent=2))
        return 0

    for label, schema, scored in results:
        print("=" * 74)
        print("INPUT: %s" % label)
        print("  shape=%-14s columns=%d rows=%d  (%s)"
              % (schema["shape"], schema["cols"], schema["rows"],
                 ", ".join(schema["semantic"]) or "no special markers"))
        print("=" * 74)
        if not scored:
            print("  no chart matched. Check that the first row is a header and")
            print("  that the table has at least two columns.")
            continue
        for rank, (sc, e, why) in enumerate(scored, 1):
            print("\n%2d. %-40s score %d" % (rank, e["name"], sc))
            print("     expects : %s" % e["data_contract"]["shape"])
            if e["data_contract"].get("files"):
                print("     reads   : %s" % ", ".join(e["data_contract"]["files"]))
            for w in why[:4]:
                print("     - %s" % w)
        print()
    return 0


def cmd_show(args):
    index = json.load(open(INDEX, encoding="utf-8"))
    for e in index["entries"]:
        if e["name"] == args.name:
            print(json.dumps(e, ensure_ascii=False, indent=2))
            return 0
    near = [e["name"] for e in index["entries"] if args.name in e["name"]]
    print("not found: %s" % args.name)
    if near:
        print("did you mean: %s" % ", ".join(near[:8]))
    return 1


def cmd_list(args):
    index = json.load(open(INDEX, encoding="utf-8"))
    for e in index["entries"]:
        if args.shape and e["data_contract"]["shape"] != args.shape:
            continue
        print("%-42s %-14s %s" % (
            e["name"], e["data_contract"]["shape"],
            ", ".join(e["data_contract"].get("files") or []) or "-"))
    return 0


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)

    d = sub.add_parser("detect", help="describe the input table")
    d.add_argument("--input", required=True)
    d.add_argument("--json", action="store_true")
    d.set_defaults(func=cmd_detect)

    m = sub.add_parser("match", help="rank gallery charts for this input")
    m.add_argument("--input", required=True)
    m.add_argument("-n", type=int, default=8)
    m.add_argument("--json", action="store_true")
    m.set_defaults(func=cmd_match)

    s = sub.add_parser("show", help="print one gallery entry")
    s.add_argument("--name", required=True)
    s.set_defaults(func=cmd_show)

    l = sub.add_parser("list", help="list gallery entries")
    l.add_argument("--shape")
    l.set_defaults(func=cmd_list)

    args = ap.parse_args()
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main())
