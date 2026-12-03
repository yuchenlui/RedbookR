#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
setup_env.py — build the chart gallery's R environment on this machine.



    python env/setup_env.py --tier core      # ~21 packages, covers ~90% of charts
    python env/setup_env.py --tier common    # ~70 packages, covers ~96%
    python env/setup_env.py --tier full      # all 94
    python env/setup_env.py --chart basic-volcano   # just what one chart needs
    python env/setup_env.py --check          # report, install nothing

Layout it produces:

    .venv/
      library/          the R packages (R_LIBS_USER points here)
      Rscript.cmd|sh    launcher that pins R_HOME/R_LIBS_USER
      env.json          what was installed, when, from where

The R *interpreter* is taken from the host (or from .venv/R if a previous run
staged one). Packages go to .venv/library so nothing leaks into the user's own
R library.

Exit codes: 0 ok, 1 install failed, 2 usage/prerequisite error.
"""
from __future__ import annotations

import argparse
import json
import os
import platform
import re
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
VENV = os.path.join(ROOT, ".venv")
LIBDIR = os.path.join(VENV, "library")
TIERS = os.path.join(HERE, "package_tiers.json")
INDEX = os.path.join(ROOT, "index.json")

# A mirror per platform keeps first installs fast from China without breaking
# anywhere else: CRAN's own Windows/macOS binaries are used when the mirror is
# unreachable.
CRAN_MIRRORS = [
    "https://mirrors.tuna.tsinghua.edu.cn/CRAN/",
    "https://cloud.r-project.org/",
]
# Posit Public Package Manager serves *Linux* binaries; CRAN itself only ships
# sources for Linux, so a source build of ggplot2 and friends takes minutes.
P3M_TEMPLATE = "https://packagemanager.posit.co/cran/__linux__/{codename}/latest"

# Four charts live on Bioconductor, not CRAN: ggtreeExtra (2 charts), ggmsa (1),
# MicrobiotaProcess (1). package_tiers.json lists them in the rare tier, but
# install.packages() only ever looks at the CRAN repo it was given — without
# these repos those four simply say "package not available" and the charts stay
# broken for anyone who did not add them by hand.
#
# The version has to match the R release: each Bioconductor release supports one
# R minor version, and asking for a package against the wrong one yields
# "dependency is not available" rather than a clear error.
BIOC_MIRRORS = [
    "https://mirrors.tuna.tsinghua.edu.cn/bioconductor",
    "https://bioconductor.org",
]

# R minor version -> Bioconductor release. Only the pairs in use are listed; an
# unknown R falls back to BiocManager's own mapping, then to no Bioc repo.
BIOC_FOR_R = {
    (4, 1): "3.14", (4, 2): "3.16", (4, 3): "3.18",
    (4, 4): "3.20", (4, 5): "3.21", (4, 6): "3.22",
}


def linux_codename():
    """
    The distribution codename P3M keys its binary repos by.

    Debian and Ubuntu both publish VERSION_CODENAME; Ubuntu additionally sets
    UBUNTU_CODENAME on derivatives such as Pop!_OS and Mint, where the plain
    codename is the derivative's own and has no P3M repo.
    """
    for p in ("/etc/os-release", "/usr/lib/os-release"):
        if not os.path.isfile(p):
            continue
        info = {}
        try:
            with open(p, encoding="utf-8", errors="replace") as fh:
                for line in fh:
                    if "=" in line:
                        k, v = line.split("=", 1)
                        info[k.strip()] = v.strip().strip('"').strip("'")
        except OSError:
            continue
        return info.get("UBUNTU_CODENAME") or info.get("VERSION_CODENAME")
    return None


def p3m_reachable(url, timeout=8):
    """A HEAD request, so an unreachable P3M falls back to CRAN instead of hanging."""
    try:
        import urllib.request
        req = urllib.request.Request(url, method="HEAD")
        urllib.request.urlopen(req, timeout=timeout).close()
        return True
    except Exception:
        return False


def resolve_repo(plat, args):
    """
    Pick a repository and the install type that matches it.

    Returns (mirror, itype, note). The type has to agree with the repo: asking
    CRAN for type="binary" on Linux fails, because CRAN publishes no Linux
    binaries at all. Only a binary-serving repo such as P3M justifies it.
    """
    if args.source:
        return (args.mirror or CRAN_MIRRORS[0], "source",
                "forced by --source")
    if args.mirror:
        explicit_p3m = ("packagemanager.posit.co" in args.mirror
                        or "r2u" in args.mirror)
        if explicit_p3m:
            return (args.mirror, "auto", "P3M binaries, from --mirror")
        return (args.mirror,
                "binary" if plat in ("windows", "macos") else "source",
                "from --mirror")
    if plat == "linux":
        cn = linux_codename()
        if cn:
            url = P3M_TEMPLATE.format(codename=cn)
            if p3m_reachable(url):
                # "auto" leaves type unset: R detects the binary tarballs from
                # the repo index. Forcing type="binary" against P3M works on
                # some R builds and errors on others.
                return (url, "auto", "P3M Linux binaries (%s)" % cn)
            return (CRAN_MIRRORS[0], "source",
                    "P3M unreachable, compiling from CRAN source")
        return (CRAN_MIRRORS[0], "source", "no distro codename, CRAN source")
    return (CRAN_MIRRORS[0], "binary", "CRAN binaries")


def r_minor(rscript):
    """(4, 2) for R 4.2.2, or None when the version cannot be read."""
    if not rscript:
        return None
    try:
        p = subprocess.run([rscript, "--vanilla", "-e", 'cat(R.version$major, R.version$minor)'],
                           capture_output=True, text=True, timeout=60)
        parts = (p.stdout or "").split()
        if len(parts) >= 2:
            return (int(parts[0]), int(parts[1].split(".")[0]))
    except Exception:
        pass
    return None


def bioc_repo(rscript, override=None):
    """
    The Bioconductor software repo for this R, or None.

    Returns (url, release). An override is used verbatim, which is how a user
    behind a different mirror points at it. When neither the table nor the
    override resolves the version the repository is skipped rather than guessed:
    the wrong Bioconductor release fails with a misleading dependency error.
    """
    base = override or BIOC_MIRRORS[0]
    rel = BIOC_FOR_R.get(r_minor(rscript))
    if not rel:
        return (None, None)
    return ("%s/packages/%s/bioc" % (base.rstrip("/"), rel), rel)



def detect_platform():
    s = platform.system().lower()
    if s.startswith("win"):
        return "windows"
    if s == "darwin":
        return "macos"
    return "linux"


def find_rscript():
    """Prefer a staged runtime; fall back to the host R."""
    staged = os.path.join(VENV, "R", "bin",
                          "Rscript.exe" if detect_platform() == "windows" else "Rscript")
    if os.path.isfile(staged):
        return staged, "staged"
    exe = shutil.which("Rscript")
    if exe:
        return exe, "host"
    # Windows commonly installs R outside PATH.
    if detect_platform() == "windows":
        for base in (r"C:\Program Files\R", r"D:\Program Files\R"):
            if not os.path.isdir(base):
                continue
            vers = sorted((d for d in os.listdir(base) if d.startswith("R-")),
                          key=lambda v: [int(x) for x in re.findall(r"\d+", v)],
                          reverse=True)
            for v in vers:
                p = os.path.join(base, v, "bin", "Rscript.exe")
                if os.path.isfile(p):
                    return p, "host"
    return None, None


def r_version(rscript):
    p = subprocess.run([rscript, "--vanilla", "-e",
                        'cat(paste(R.version$major, R.version$minor, sep="."))'],
                       capture_output=True, text=True, timeout=120)
    return (p.stdout or "").strip()


def cr_rep(rscript):
    try:
        p = subprocess.run([rscript, "--vanilla", "-e",
                            'cat(paste(R.version$major, R.version$minor, sep="."))'],
                           capture_output=True, text=True, timeout=120)
        ver = (p.stdout or "").strip()
        parts = ver.split(".")
        return "%s.%s" % (parts[0], parts[1]) if len(parts) >= 2 else ver
    except Exception:
        return None


def installed_packages(rscript=None):
    """
    Package names visible to the environment.

    Two directories matter, and scanning only the first produces phantom
    "missing" entries for packages R ships itself: survival, Matrix, MASS and
    the rest live in the interpreter's own library. A staged runtime keeps its
    copy under .venv/R/library; a host interpreter puts it beside the binary.
    """
    dirs = [LIBDIR]

    staged = os.path.join(VENV, "R", "library")
    dirs.append(staged)

    if rscript:
        p = subprocess.run(
            [rscript, "--vanilla", "-e",
             'cat(.libPaths(), sep="\\n")'],
            capture_output=True, text=True, timeout=120)
        for line in (p.stdout or "").splitlines():
            line = line.strip()
            if line and os.path.isdir(line):
                dirs.append(line)

    found = set()
    for d in dirs:
        if not os.path.isdir(d):
            continue
        for name in os.listdir(d):
            if name.startswith("00LOCK") or not os.path.isdir(os.path.join(d, name)):
                continue
            found.add(name)
    return found


def write_launcher(rscript_kind):
    """Windows gets a .cmd, everything else a .sh. Both pin the same two vars."""
    if detect_platform() == "windows":
        path = os.path.join(VENV, "Rscript.cmd")
        # Choose the interpreter into a variable, then run it, then exit with
        # its status — all at the top level, no parenthesised block.
        #
        # `if exist (...) ( cmd & exit /b %ERRORLEVEL% )` looks equivalent and
        # is not: cmd.exe expands %ERRORLEVEL% when it parses the block, which
        # is before the command inside it runs. The launcher then reports the
        # stale value and every failing script looks like a success.
        body = (
            "@echo off\r\n"
            "rem Run R against this project's own package library.\r\n"
            "setlocal\r\n"
            "set \"R_HOME=%~dp0R\"\r\n"
            "set \"R_LIBS_USER=%~dp0library\"\r\n"
            "set \"LC_ALL=\"\r\n"
            "set \"LANG=\"\r\n"
            "set \"LC_CTYPE=\"\r\n"
            "set \"RSCRIPT=%R_HOME%\\bin\\Rscript.exe\"\r\n"
            "if not exist \"%RSCRIPT%\" set \"RSCRIPT=Rscript\"\r\n"
            "\"%RSCRIPT%\" --no-init-file --no-environ %*\r\n"
            "exit /b %ERRORLEVEL%\r\n")
    else:
        path = os.path.join(VENV, "Rscript.sh")
        body = ("#!/bin/sh\n"
                "# Run R against this project's own package library.\n"
                'here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)\n'
                'if [ -x "$here/R/bin/Rscript" ]; then\n'
                '  R_HOME="$here/R" R_LIBS_USER="$here/library" \\\n'
                '    "$here/R/bin/Rscript" --no-init-file --no-environ "$@"\n'
                "else\n"
                '  R_LIBS_USER="$here/library" \\\n'
                '    Rscript --no-init-file --no-environ "$@"\n'
                "fi\n")
    with open(path, "w", encoding="utf-8", newline="") as fh:
        fh.write(body)
    if detect_platform() != "windows":
        os.chmod(path, 0o755)
    return path


# --------------------------------------------------------------------------
# The installer R script is generated rather than shipped so it can embed the
# resolved paths and mirrors.
# --------------------------------------------------------------------------
INSTALL_R = r'''
args <- commandArgs(trailingOnly = TRUE)
pkgfile <- args[1]
lib     <- args[2]
mirror  <- args[3]
itype   <- args[4]
bioc    <- if (length(args) >= 5L && nzchar(args[5])) args[5] else NA_character_

pkgs <- readLines(pkgfile)
pkgs <- trimws(pkgs)
pkgs <- pkgs[nzchar(pkgs)]

# CRAN first, then Bioconductor when the caller resolved a release. Both have to
# be present in one repos vector, otherwise a package that lives on Bioconductor
# reports "not available" even though the name is correct.
repos <- c(CRAN = mirror)
if (!is.na(bioc)) {
  repos <- c(repos,
             BioCsoft = bioc,
             BioCann  = sub("/bioc$", "/data/annotation", bioc),
             BioCexp  = sub("/bioc$", "/data/experiment", bioc))
}
options(repos = repos, timeout = 900, Ncpus = 1L)
.libPaths(c(lib, .libPaths()))
dir.create(lib, recursive = TRUE, showWarnings = FALSE)

cat("target library :", lib, "\n")
cat("CRAN mirror    :", mirror, "\n")
cat("Bioconductor   :", if (is.na(bioc)) "not configured" else bioc, "\n")

cat("preferred type :", itype, "\n")
cat("requested      :", length(pkgs), "packages\n\n")

present <- function(p) {
  length(find.package(p, quiet = TRUE)) > 0L &&
    requireNamespace(p, quietly = TRUE)
}

# Try the preferred type, then fall back to a source build.
#
# CRAN only builds binaries for the current R release and a little way back, and
# it prunes old binary zips as versions move on. So an older R will list a
# package in the index yet have no zip to download. Falling back to source
# turns "no binary for this R" from a hard failure into a compile — which needs
# a toolchain on Windows (Rtools) but nothing extra on Linux or macOS.
#
# itype is "binary", "source" or "auto". "auto" leaves `type` unset so R reads
# the repository index: P3M advertises its Linux binaries there, and a forced
# type="binary" is rejected by some R builds. On a plain CRAN Linux mirror
# "auto" resolves to a source build by itself.
attempt <- function(p) {
  if (itype == "auto") {
    suppressWarnings(try(
      install.packages(p, lib = lib, quiet = TRUE),
      silent = TRUE))
    if (present(p)) return("auto")
  } else if (itype != "source") {
    suppressWarnings(try(
      install.packages(p, lib = lib, type = itype, quiet = TRUE),
      silent = TRUE))
    if (present(p)) return("binary")
  }
  suppressWarnings(try(
    install.packages(p, lib = lib, type = "source", quiet = TRUE),
    silent = TRUE))
  if (present(p)) return("source")
  if (itype == "source") {
    # Some packages ship binaries even where sources are the default.
    suppressWarnings(try(
      install.packages(p, lib = lib, type = "binary", quiet = TRUE),
      silent = TRUE))
    if (present(p)) return("binary")
  }
  NA_character_
}

ok <- character(0); bad <- character(0)
for (p in pkgs) {
  if (present(p)) {
    cat(sprintf("  %-18s present\n", p)); ok <- c(ok, p); next
  }
  cat(sprintf("  %-18s installing... ", p)); flush.console()
  how <- tryCatch(attempt(p), error = function(e) {
    cat("\n      error: ", conditionMessage(e), "\n", sep = ""); NA_character_)
  if (is.na(how)) { cat("FAILED\n"); bad <- c(bad, p) }
  else { cat("ok (", how, ")\n", sep = ""); ok <- c(ok, p) }
}

cat("\n", strrep("-", 62), "\n", sep = "")
cat("installed :", length(ok), "\n")
cat("failed    :", length(bad), "\n")
if (length(bad)) {
  cat("  ", paste(bad, collapse = ", "), "\n")
  cat("\n  For a source fallback on Windows you need Rtools matching this R:\n")
  cat("    https://cran.r-project.org/bin/windows/Rtools/\n")
}
writeLines(bad, file.path(dirname(pkgfile), "failed_packages.txt"))
'''


def write_manifest(rscript, plat, scope, have, missing):
    """
    Record what this environment contains.

    Written by --check as well as by installs: checking is what people do after
    adding a package by hand, so it is the moment the manifest would otherwise
    drift out of date.
    """
    manifest_p = os.path.join(VENV, "env.json")
    manifest = {}
    if os.path.isfile(manifest_p):
        try:
            manifest = json.load(open(manifest_p, encoding="utf-8"))
        except ValueError:
            manifest = {}
    manifest.update({
        "platform": plat,
        "r_version": r_version(rscript) if rscript else None,
        "library": LIBDIR,
        "library_count": len(have),
        "packages": sorted(have),
        "last_checked": time.strftime("%Y-%m-%d %H:%M:%S"),
        "scope": scope,
        "missing": sorted(missing),
    })
    os.makedirs(VENV, exist_ok=True)
    with open(manifest_p, "w", encoding="utf-8") as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=1)
    return manifest_p


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--tier", choices=["core", "common", "full"], default="core")
    ap.add_argument("--chart", help="install only what this chart needs")
    ap.add_argument("--check", action="store_true", help="report and exit")
    ap.add_argument("--mirror", help="override the CRAN mirror")
    ap.add_argument("--bioc-mirror",
                    help="override the Bioconductor mirror (default: TUNA); "
                         "the release is still derived from this R version")
    ap.add_argument("--source", action="store_true",
                    help="compile from source even where binaries exist "
                         "(Linux: off by default, P3M binaries are used)")
    ap.add_argument("--json", action="store_true")
    args = ap.parse_args()

    plat = detect_platform()
    rscript, kind = find_rscript()

    # ---- decide what to install -------------------------------------------
    tiers = json.load(open(TIERS, encoding="utf-8"))
    if args.chart:
        per = tiers["per_chart"].get(args.chart)
        if per is None:
            near = [c for c in tiers["per_chart"] if args.chart in c]
            raise SystemExit("unknown chart: %s%s" % (
                args.chart, ("\n  close: " + ", ".join(near[:8])) if near else ""))
        wanted = per["packages"]
        scope = "chart:%s" % args.chart
    else:
        t = tiers["tiers"]
        wanted = list(t["core"]["packages"])
        if args.tier in ("common", "full"):
            wanted += t["common"]["packages"]
        if args.tier == "full":
            wanted += t["rare"]["packages"]
        scope = "tier:%s" % args.tier

    have = installed_packages(rscript) if rscript else set()
    missing = [p for p in wanted if p not in have]

    # The tier table has core/common/rare; "full" is the union of all three, so
    # it has no entry of its own.
    tier_note = {
        "core": "covers about 90% of the gallery with ~21 packages",
        "common": "raises coverage to about 96%",
        "full": "every package the gallery uses (94 total)",
    }.get(args.tier)

    report = {
        "platform": plat,
        "scope": scope,
        "rscript": rscript,
        "rscript_kind": kind,
        "r_version": r_version(rscript) if rscript else None,
        "library": LIBDIR,
        "requested": len(wanted),
        "already_present": len(wanted) - len(missing),
        "missing": missing,
        "coverage_note": None if args.chart else tier_note,
    }

    if not args.json and not args.check:
        print("=" * 68)
        print("chart gallery - R environment setup")
        print("  platform  : %s" % plat)
        print("  R         : %s (%s)" % (rscript or "NOT FOUND", kind or "-"))
        print("  R version : %s" % report["r_version"])
        print("  library   : %s" % LIBDIR)
        print("  scope     : %s -> %d package(s)" % (scope, len(wanted)))
        print("  to install: %d" % len(missing))
        print("=" * 68)

    if not rscript:
        print("\nNo R interpreter found.\n", file=sys.stderr)
        print("  Debian/Ubuntu : sudo apt-get install -y r-base-dev", file=sys.stderr)
        print("  RHEL/Fedora   : sudo dnf install -y R-devel", file=sys.stderr)
        print("  macOS         : brew install r", file=sys.stderr)
        print("  Windows       : https://cran.r-project.org/bin/windows/base/",
              file=sys.stderr)
        print("\n  Or let conda supply R and every system dependency at once:", file=sys.stderr)
        print("    mamba create -n redbookr -c conda-forge r-base r-ggplot2 r-sf", file=sys.stderr)
        return 2

    if args.check:
        sysdeps = os.path.join(HERE, "linux_sysdeps.json")
        if plat == "linux" and os.path.isfile(sysdeps):
            d = json.load(open(sysdeps, encoding="utf-8"))
            if d.get("apt_packages"):
                print("\nLinux system libraries that may be required:")
                print("  sudo apt-get install -y %s" % " ".join(d["apt_packages"]))
        if args.json:
            print(json.dumps(report, ensure_ascii=False, indent=2))
        else:
            print("\nmissing (%d): %s" % (len(missing), ", ".join(missing) or "-"))
        # Keep the inventory current. A --check is usually run right after
        # adding packages by hand, and that is exactly when the manifest would
        # otherwise go stale.
        write_manifest(rscript, plat, scope, have, missing)
        return 0

    if not missing:
        write_launcher(kind)
        print("\nNothing to do — every requested package is present.")
        print("launcher: %s" % write_launcher(kind))
        return 0

    # ---- install -----------------------------------------------------------
    os.makedirs(LIBDIR, exist_ok=True)
    mirror, itype, repo_note = resolve_repo(plat, args)

    bioc_url, bioc_rel = bioc_repo(rscript, args.bioc_mirror)
    if bioc_url:
        repo_note += "; Bioconductor %s" % bioc_rel
    else:
        repo_note += "; Bioconductor not configured"

    # Linux only: the three packages that name a C library cannot compile
    # without it, and the error R gives ("there is no package called 'sf'") does
    # not say which apt package is missing. Say it before the build starts.
    hard = []
    sysdeps = os.path.join(HERE, "linux_sysdeps.json")
    if plat == "linux" and os.path.isfile(sysdeps):
        try:
            d = json.load(open(sysdeps, encoding="utf-8"))
            hard = [h for h in d.get("hard", []) if h["package"] in missing]
        except (ValueError, KeyError):
            hard = []
    if hard and itype == "source":
        print("\nThese packages need system libraries and will compile from source:")
        for h in hard:
            print("  %-10s %s" % (h["package"], h.get("sysreq", "")))
        if os.path.isfile(sysdeps):
            d = json.load(open(sysdeps, encoding="utf-8"))
            if d.get("apt_packages"):
                print("\n  Debian/Ubuntu : sudo apt-get install -y %s"
                      % " ".join(d["apt_packages"]))
                print("  RHEL/Fedora   : sudo dnf install -y gdal-devel geos-devel "
                      "proj-devel openssl-devel libxml2-devel glpk-devel gmp-devel")
        print()

    print("  mirror    : %s" % mirror)
    print("  install   : %s (%s)\n" % (itype, repo_note))
    report.update({"mirror": mirror, "install_type": itype, "repo_note": repo_note})

    pkgfile = os.path.join(VENV, "wanted_packages.txt")
    with open(pkgfile, "w", encoding="utf-8", newline="\n") as fh:
        fh.write("\n".join(missing) + "\n")

    install_r = os.path.join(VENV, "_install.R")
    with open(install_r, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(INSTALL_R)

    t0 = time.time()
    proc = subprocess.run([rscript, "--vanilla", install_r, pkgfile, LIBDIR, mirror, itype,
                           bioc_url or ""],
                          capture_output=True, text=True, encoding="utf-8",
                          errors="replace")
    print(proc.stdout or "")
    if proc.stderr and proc.stderr.strip():
        print("--- R stderr ---")
        print(proc.stderr.strip()[-2500:])

    failed_file = os.path.join(VENV, "failed_packages.txt")
    failed = []
    if os.path.isfile(failed_file):
        failed = [l.strip() for l in open(failed_file, encoding="utf-8") if l.strip()]

    now_have = installed_packages(rscript)
    report.update({
        "elapsed_s": round(time.time() - t0, 1),
        "installed_now": len([p for p in missing if p in now_have]),
        "failed": failed,
        "library_total": len(now_have),
    })

    launcher = write_launcher(kind)
    manifest_p = os.path.join(VENV, "env.json")
    manifest = {}
    if os.path.isfile(manifest_p):
        try:
            manifest = json.load(open(manifest_p, encoding="utf-8"))
        except ValueError:
            manifest = {}
    manifest.update({
        "platform": plat,
        "r_version": report["r_version"],
        "library": LIBDIR,
        "library_count": len(now_have),
        "packages": sorted(now_have),
        "last_setup": time.strftime("%Y-%m-%d %H:%M:%S"),
        "scope": scope,
        "failed": failed,
    })
    with open(manifest_p, "w", encoding="utf-8") as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=1)

    print("\n" + "=" * 68)
    print("done in %.0fs" % report["elapsed_s"])
    print("  library    : %d packages" % len(now_have))
    print("  this run   : +%d" % report["installed_now"])
    if failed:
        print("  FAILED     : %s" % ", ".join(failed))
    print("  launcher   : %s" % launcher)
    print("=" * 68)

    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
