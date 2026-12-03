---
name: redbookr
description: Turn a data table — Excel, CSV, or pasted text — into a figure: match it against a library of 147 cleaned R chart templates, render the chosen chart, then iterate on the layout until it is right. Bundles its own R environment, so there is no R setup to do.
license: MIT
---

# RedBookR

**An agent skill that turns data tables into publication-quality figures.**

1. **Read the table.** Column types, overall shape (long / wide matrix / paired),
   and what the data appears to be (survival, differential expression, enrichment…).
2. **Match charts.** Rank the 147 templates and say why each one was suggested.
3. **Render.** Feed the data to the chosen template and show the result.
4. **Iterate.** Edit `code.R` against the user's feedback until the layout is right.

R and every package come with the project, so nothing needs installing on the
user's machine beyond Python. A hands-on operating guide for agents is in
[`agent/README.md`](agent/README.md).

## Setup

Build the environment once, before the first chart:

```bash
python env/setup_env.py --check          # report what is missing, install nothing
python env/setup_env.py --tier core      # ~21 packages, covers ~90% of the library
```

Install **on the machine that will render**, not on your laptop. R packages
contain compiled code, so a library built on Windows does not load on a Linux
server and vice versa — and the `.venv/` is per-machine for exactly that reason.
If the user's target is a remote Linux box, run `setup_env.py` there over SSH;
do not copy `.venv` across.

The installer decides the platform itself and picks the right artifact: CRAN
binaries on Windows and macOS, Posit Package Manager **Linux binaries** on Linux
(resolved from the distribution codename), CRAN source only as a fallback. See
[Platforms](#platforms) for what to do when P3M is blocked.

Package usage is steeply skewed, so the installer works in tiers rather than
taking everything up front:

| Tier | Packages | Chart coverage | When |
|------|---------:|---------------:|------|
| `core` | ~21 | ~90% | default; do this first |
| `common` | +49 | ~96% | if the user wants broader coverage up front |
| `rare` | +23 | 100% | per chart, on demand |

Twenty-one packages reach ninety percent of the library; the remaining twenty-three
serve one or two charts each. Install those individually when one is actually asked for:

```bash
python env/setup_env.py --chart basic-volcano
```

Do not pre-install the `rare` tier. It costs minutes and most of it will never be used.

Call the interpreter by path — there is nothing to activate:

```bash
.venv/Rscript.cmd  script.R      # Windows
.venv/Rscript.sh   script.R      # Linux, macOS
```

The launcher pins `R_HOME` and `R_LIBS_USER` to the project and clears the `LC_*`
variables, which otherwise produce three startup warnings per run. Without a staged
runtime it falls back to the system `Rscript`.

### Platforms

The chart code is portable; only installation differs. Windows and macOS take CRAN
binaries. CRAN publishes **sources only for Linux**, so a plain install would
compile everything — `setup_env.py` therefore switches to Posit Package Manager,
which serves Linux binaries for the host's distribution codename. That happens
automatically; no flag needed:

```bash
python env/setup_env.py --tier core      # Linux: resolves P3M <codename> itself
```

If P3M is unreachable the installer falls back to compiling from CRAN source, and
says so. To force source, pass `--source`. To supply R and the system libraries
together without sudo:

```bash
mamba create -n redbookr -c conda-forge r-base r-sf
```

Eighty-eight of the ninety-three packages are pure R. Only three name a C library,
and of those just one is genuinely required — `sf`, used by the map charts, needing
GDAL, GEOS and PROJ. `GGally` wants openssl, which is nearly always present, and
`igraph`'s system requirements are all optional.

### Known gaps

- `ggcor` has been removed from CRAN entirely, including its archive. It affects one
  chart, `mantel-correlation`. The author's repository is gone too; install from
  <https://github.com/Github-Yilei/ggcor>, or skip that chart. Note that
  `ComplexHeatmap` also exports `anno_link()`, which shadows the ggcor function of
  the same name — that template calls `ggcor::anno_link()` explicitly.
- Older R versions have fewer prebuilt binaries available: CRAN only builds for the
  current release and a little way back, and prunes the rest. R 4.4 or newer is
  recommended.
- Package installation is serial by design. Concurrent installs collide on the
  library's lock files and fail with `cannot remove earlier installation, is it in use?`,
  which reads like a permissions problem but is not.

## Standard workflow

```bash
python scripts/gallery.py detect --input user_data.xlsx
python scripts/gallery.py match  --input user_data.xlsx -n 8
python scripts/render.py --chart basic-volcano --input user_data.xlsx
```

For pasted data use `--input -` to read from stdin.

`render.py` prints `status`, the figure paths, and any `warn` lines. Show the figure
to the user and pass the warnings on; do not swallow them.

### What render.py does

| Step | Detail |
|------|--------|
| Stage a work directory | `runs/<timestamp>_<chart>/` by default |
| Copy `code.R` | from `gallery/<chart>/` |
| Seed sample data | the chart's own side files (`group.txt`, a map GeoJSON) so a missing auxiliary file does not abort the run |
| Overwrite the primary input | the user's table, written as the filename the chart expects |
| Supply a graphics device | only if the script does not open one — see below |
| Run | `run_chart.R` sets the working directory and sources the script as UTF-8 |
| Collect figures | copied to `<outdir>/figures/` and reported as JSON |

### Graphics devices

Most of the library was written to be run line by line in RStudio, where a trailing
`ggplot(...)` appears in the Plots pane. Submitted to `Rscript`, such a script exits
successfully and writes nothing at all. Seventy-four of the 147 templates have no
`pdf()` or `ggsave()` call.

`run_chart.R` compensates: when the script opens no device, the driver opens a PDF
first, so every figure the script draws lands in the file — including the implicit
print of a bare `ggplot` object on the last line. Several figures become several PDF
pages.

- Size comes from `--width` and `--height` in inches (default 8×6) when the driver
  supplies the device. When the script opens its own, the script's dimensions win.
- The check matches actual calls, so a commented-out `pdf(...)` does not suppress it.

Read `status` carefully when a run produces no figure:

- `no-figure` — the script ran but drew nothing; usually a column-name mismatch
  caused a plotting call to receive an empty frame.
- `failed` — the script raised; see `stderr_tail`.

## Choosing a chart

`gallery.py match` scores each template and reports why it scored. The signals:

- **Shape agreement** carries the most weight. A long table matches long-format
  templates; a wide matrix matches matrix templates.
- **Column names** that already appear in a template's own sample data add weight.
- **Semantics** inferred from column names steer the ranking:

| Present in the table | Steered toward |
|---|---|
| `futime` + `fustat`, or `time` + `status` | survival curves |
| `logFC` + `pvalue` / `padj` | volcano plots |
| `term` / `pathway` + `pvalue` | GO, KEGG, GSEA enrichment |
| `HR` / `OR` + `lower` / `upper` | forest plots |
| `TPR` / `FPR` / `AUC` | ROC curves |
| a grouping column plus a value column | box, violin, bar, scatter |
| feature names down one column, samples across | heatmaps, correlation, circos |

Present the top three to five candidates with their trade-offs — how many input
files each needs, whether column names would have to be edited — and let the user
choose. People usually know which figure they want better than the ranking does.

## Iterating on layout

Rendering is the starting point, not the deliverable. When the user asks for changes:

1. Edit the copy under `runs/<run>/work/code.R`. Editing `gallery/<chart>/code.R`
   instead changes the template for every future run.
2. Re-render with `--workdir <same directory>` to reuse the data already staged there.
3. Change one thing at a time and show the result, so a regression has an obvious cause.

| Request | Where to change it |
|---|---|
| Colours | `values` in `scale_fill_manual` / `scale_color_manual`, or a different `RColorBrewer` palette |
| Font sizes | `theme(axis.text = element_text(size = ...))`, `base_size` |
| Cramped or odd spacing | dimensions in `pdf(file = ..., width =, height =)`, `theme(plot.margin =)` |
| Remove the legend | `theme(legend.position = "none")` |
| Overlapping x labels | `theme(axis.text.x = element_text(angle = 45, hjust = 1))` |
| Add or drop significance marks | `geom_signif(...)`, `stat_compare_means(...)` |
| Different test | `geom_signif(test = "t.test")` → `"wilcox.test"` |
| PNG instead of PDF | replace `pdf(...)` with `png(..., res = 300)` and keep `dev.off()` paired |

Always run the chart before replying. Never report a change that has not been rendered.

## Data contracts

Each `gallery/<chart>/meta.json` records the shape of input the script expects.
This is what decides whether a chart can read a given table at all.

| Shape | Layout | Example |
|---|---|---|
| `two-column` | identifier plus measure | an edge list, a ranked count |
| `long` | grouping column plus value column | group comparison, survival data |
| `matrix` | features down column one, samples across | expression matrix |
| `numeric-matrix` | all numeric | a plain matrix |
| `table` | anything else | composite figures |
| `builtin` | reads no file; uses an R demo dataset | must be adapted first |
| `undetected` | ships data, read pattern unclear | read `code.R` to confirm |
| `unknown` | not tabular | FASTA, GeoJSON, Newick |

The last three cannot take the user's table as-is. Matching penalises them, but if
one is chosen anyway the data source inside `code.R` has to be rewritten first.

`detail[].columns` lists the column names in the template's sample data. Scripts
select columns by name, so a table using different names needs the script edited
rather than the table reshaped. `render.py` reports when the supplied names share
nothing with the expected ones.

## Limitations to pass on

- Twenty charts run on R demo data and cannot plot the user's table without edits.
- Four need a read of `code.R` before they will accept real data.
- Legacy `.xls` is not supported; `openpyxl` reads `.xlsx` only. Ask for a re-save.
- Some charts read two files — an expression matrix plus a clinical annotation, for
  instance — and expect them to agree on sample names. The report says which files
  were staged; if the two disagree the join returns nothing.
- Non-tabular inputs (FASTA, map GeoJSON, phylogenetic trees) fall outside matching.
  Ask what the user wants rather than guessing.
- Templates ship as-is under MIT. Verify statistics and conventions before a
  figure goes into a submission.

## Layout

```
gallery/<chart>/       code.R, meta.json, sample data, reference render
index.json             every entry and its data contract
scripts/
  gallery.py           detect / match / show / list
  render.py            staging, execution, figure collection
  run_chart.R          R driver: workdir, encoding, graphics device
env/
  setup_env.py         tiered installer
  package_tiers.json   tiers and per-chart requirements
  linux_sysdeps.json   which packages need system libraries
```

Names follow `<function>-<chart>` in kebab case — `differential-boxplot`,
`significance-barplot`, `correlation-heatmap`, `discrete-survival`. The function
comes first so related figures sort together; the name is the argument to `--chart`.

## Verification

Each template is run against the data shipped beside it, with all external paths
moved out of the way. **All 147 currently pass** on ggplot2 3.5.x. Coverage
depends on what is installed, so check a new machine with
`python env/setup_env.py --check` — four charts need Bioconductor packages and
one needs `ggcor` from GitHub.

Three failure modes worth knowing, because all three once produced false
positives:

- **A script can exit 0 and draw nothing.** Most templates were written for
  RStudio, where a trailing bare `ggplot(...)` shows up in the Plots pane. Under
  `Rscript` that auto-print does not happen, so the script runs cleanly and the
  figure comes out blank. `run_chart.R` passes `print.eval = TRUE` to `source()`
  to restore the behaviour.
- **A file can exist and be empty.** A script that errors after opening a device
  still leaves the file behind. Check the ink, not the file.
- **Exit codes can be lost.** A `.cmd` launcher that runs the interpreter inside
  an `if (...)` block loses its status: cmd.exe expands `%ERRORLEVEL%` when the
  block is parsed, before the command runs. The launcher here chooses the
  interpreter into a variable and runs it at the top level.

### ggplot2 version

The templates are mixed: most charts need ggplot2 3.x, a few use 4.0 APIs. Pinning
**3.5.2** gives the most working charts. 4.0 moved `ggplot` from S4 to S7, and
several packages here reach into internals that changed.
