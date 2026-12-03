<div align="center">

# RedBookR

**Data table in. Publication figure out.**

[![repo](https://img.shields.io/badge/github-yuchenlui%2FRedBookR-181717?logo=github)](https://github.com/yuchenlui/RedBookR) ![charts](https://img.shields.io/badge/charts-147-1a5276) ![verified](https://img.shields.io/badge/verified-147%2F147-brightgreen) ![R](https://img.shields.io/badge/R-4.2%2B-276DC3) ![platform](https://img.shields.io/badge/platform-Windows%20%7C%20Linux%20%7C%20macOS-lightgrey) ![license](https://img.shields.io/badge/license-MIT-green)

</div>

---

<div align="justify">

Give it a spreadsheet — Excel, CSV, or a selection pasted data — and an
agent using this skill does the rest: it reads the table, draws the figures
your data can support, and keeps refining the layout until it is right.

**No idea which chart to make? That is the point.** Hand over the file and the
agent works it out for you. If you would rather choose first, browse the
147-chart gallery, point at a figure you like, and the agent adapts it to your
data.

<table>
<tr>
<td align="center" width="25%"><img src="gallery/multigroup-volcano/Rplot.png" width="230"><br><sub>Volcano · differential expression</sub></td>
<td align="center" width="25%"><img src="gallery/basic-annotated-heatmap/heatmap.png" width="230"><br><sub>Heatmap · expression matrix</sub></td>
<td align="center" width="25%"><img src="gallery/grouped-significance-boxplot/Rplot.png" width="230"><br><sub>Box plot · group comparison</sub></td>
<td align="center" width="25%"><img src="gallery/stacked-barplot-errorbar/Rplot.png" width="230"><br><sub>Stacked bar · composition</sub></td>
</tr>
<tr>
<td align="center" width="25%"><img src="gallery/significance-mean-scatter/Rplot.png" width="230"><br><sub>Scatter · correlation</sub></td>
<td align="center" width="25%"><img src="gallery/annotated-sankey/preview.png" width="230"><br><sub>Sankey · flows</sub></td>
<td align="center" width="25%"><img src="gallery/faceted-radar/Rplot03.png" width="230"><br><sub>Radar · multivariate profile</sub></td>
<td align="center" width="25%"><img src="gallery/basic-raincloud/Rplot.png" width="230"><br><sub>Raincloud · distribution</sub></td>
</tr>
<tr>
<td align="center" width="25%"><img src="gallery/china-map-scatter-barplot/Rplot.png" width="230"><br><sub>Map · sampled sites</sub></td>
<td align="center" width="25%"><img src="gallery/basic-bubble/Rplot.png" width="230"><br><sub>Bubble · category</sub></td>
<td align="center" width="25%"><img src="gallery/basic-wordcloud/Rplot.png" width="230"><br><sub>Word cloud · terms</sub></td>
<td align="center" width="25%"><img src="gallery/annotated-venn/Rplot.png" width="230"><br><sub>Venn · shared sets</sub></td>
</tr>
</table>

Every image above is a real render from the library — the same script you get,
on the sample data shipped beside it.

---

## What it does

```
   your table          detect            match              render
  ┌──────────┐     ┌───────────┐    ┌───────────┐     ┌───────────┐
  │gene logFC│ ──► │ shape     │ ──►│ ranked    │ ──► │ vol.pdf   │
  │P53   2.31│     │ semantics │    │ candidates│     │     +     │
  │MYC  -1.87│     │ columns   │    │ + reasons │     │  iterate  │
  └──────────┘     └───────────┘    └───────────┘     └───────────┘
```

- **147 templates**, across 16 chart families, each a real runnable R script.
- **Explainable matching** — every suggestion comes with the reasons it scored,
  so a recommendation can be argued with rather than trusted.
- **Iteration built in** — the rendered figure is the start of a conversation.
  Colours, labels, spacing, tests: change one line, re-render, compare.
- **Nothing to configure** — the R environment installs itself in tiers. The
  only prerequisite is Python on the target machine.

---

## Quick start

```bash
git clone https://github.com/yuchenlui/RedBookR.git
cd RedBookR

python env/setup_env.py --tier core          # build the R environment once
python scripts/gallery.py detect --input data.xlsx
python scripts/gallery.py match  --input data.xlsx -n 8
python scripts/render.py --chart basic-volcano --input data.xlsx
```

`detect` reads the table, `match` ranks the charts that fit, `render` draws one:

```
chart   : basic-volcano
status  : ok  (2.2s, exit 0)
data    : input.txt  <- user table
figure  : runs/20261203-1200_basic-volcano/figures/vol.pdf
```

The figures land in `runs/<timestamp>_<chart>/figures/`. The staged work
directory is kept alongside them, with the exact `code.R` that produced the
figure.

Pasted data works too — `--input -` reads a table from stdin.

---

## Pick a chart from the data

Column names are enough to steer the choice:

| What the table contains | What it becomes |
|---|---|
| `logFC` + `pvalue` / `padj` | volcano plots |
| `futime` + `fustat`, or `time` + `status` | survival curves |
| `term` / `pathway` + `pvalue` | GO, KEGG, GSEA enrichment |
| `HR` / `OR` + `lower` / `upper` | forest plots |
| `TPR` / `FPR` / `AUC` | ROC curves |
| a grouping column plus a value column | box, violin, bar, scatter |
| feature names down one column, samples across | heatmaps, correlation, circos |

`match` scores every template against the table's shape, column names, and
semantics, and prints the reasoning behind the ranking. Present the top
candidates and choose together — people usually know which figure they want
better than the ranking does.

---

## The gallery

All 147 charts, grouped by family. The name in `code` is the folder under
`gallery/`, and it is the argument to `--chart`.

> Names read `<function>-<chart>`, so the purpose comes first and related
> figures sort together.

| Family | Charts | | Family | Charts |
|---|---:|---|---|---:|
| [Bar charts](#family-bar-charts) | 21 | | [Survival & clinical](#family-survival-clinical) | 8 |
| [Box & violin](#family-box-violin) | 14 | | [Lines & time series](#family-lines-time-series) | 9 |
| [Scatter & regression](#family-scatter-regression) | 16 | | [Bubble, dot & lollipop](#family-bubble-dot-lollipop) | 10 |
| [Distribution](#family-distribution) | 6 | | [Circular & polar](#family-circular-polar) | 9 |
| [Heatmaps](#family-heatmaps) | 13 | | [Venn, sets & flows](#family-venn-sets-flows) | 14 |
| [Volcano & differential](#family-volcano-differential) | 4 | | [Trees & sequences](#family-trees-sequences) | 6 |
| [Correlation & networks](#family-correlation-networks) | 4 | | [Maps](#family-maps) | 3 |
| [Enrichment](#family-enrichment) | 3 | | [Specialty](#family-specialty) | 7 |

---

<a id="family-bar-charts"></a>

### Bar charts · 21

*One category column plus one value column, or a wide matrix if the chart groups by sample.*

<p align="center">
  <img src="gallery/stacked-barplot-errorbar/Rplot.png" width="340" alt="stacked-barplot-errorbar">
  <br>
  <sub>example output — <code>stacked-barplot-errorbar</code></sub>
</p>

| Bar charts | | |
|:--:|:--:|:--:|
| `count-barplot` | `basic-barplot` | `significance-barplot` |
| `categorical-barplot` | `faceted-barplot` | `nested-significance-barplot` |
| `pattern-significance-barplot` | `basic-stacked-barplot` | `stacked-barplot-errorbar` |
| `proportion-stacked-barplot` | `nested-faceted-stacked-barplot` | `bidirectional-barplot` |
| `bidirectional-stacked-barplot` | `side-by-side-stacked-barplot` | `basic-butterfly-barplot` |
| `deviation-barplot` | `dual-axis-barplot` | `faceted-errorbar-barplot` |
| `grouped-significance-bar-scatter` | `paired-significance-bar-scatter` | `broken-axis-significance-bar-scatter` |

<a id="family-box-violin"></a>

### Box & violin · 14

*A grouping column and a numeric column — the layout of a long-format measurement table.*

<p align="center">
  <img src="gallery/multipanel-scatter-box-violin/plot.png" width="340" alt="multipanel-scatter-box-violin">
  <br>
  <sub>example output — <code>multipanel-scatter-box-violin</code></sub>
</p>

| Box & violin | | |
|:--:|:--:|:--:|
| `ranked-boxplot` | `differential-boxplot` | `multigene-differential-boxplot` |
| `multigroup-differential-boxplot` | `faceted-boxplot` | `grouped-boxplot` |
| `grouped-significance-boxplot` | `multigroup-boxplot` | `within-group-trend-boxplot` |
| `basic-violinplot` | `multigene-violinplot` | `faceted-violinplot` |
| `striped-violinplot` | `multipanel-scatter-box-violin` |  |

<a id="family-scatter-regression"></a>

### Scatter & regression · 16

*Two or more numeric columns, optionally with a grouping column for colour or facets.*

<p align="center">
  <img src="gallery/significance-mean-scatter/Rplot.png" width="340" alt="significance-mean-scatter">
  <br>
  <sub>example output — <code>significance-mean-scatter</code></sub>
</p>

| Scatter & regression | | |
|:--:|:--:|:--:|
| `correlation-scatter` | `basic-density-scatter` | `annotated-region-scatter` |
| `grouped-scatter` | `grouped-size-scatter` | `grouped-confidence-ellipse-scatter` |
| `grouped-polynomial-regression` | `grouped-polynomial-fit` | `faceted-regression-scatter` |
| `marginal-regression-scatter` | `regression-errorbar-scatter` | `connected-errorbar-scatter` |
| `significance-mean-scatter` | `dual-axis-letter-scatter` | `basic-linear-correlation` |
| `multipanel-grouped-distribution` |  |  |

<a id="family-distribution"></a>

### Distribution · 6

*A numeric column per group; ridgeline and raincloud also take a wide matrix of groups.*

<p align="center">
  <img src="gallery/basic-ridgeline/Rplot.png" width="340" alt="basic-ridgeline">
  <br>
  <sub>example output — <code>basic-ridgeline</code></sub>
</p>

| Distribution | | |
|:--:|:--:|:--:|
| `basic-ecdf` | `basic-ridgeline` | `grouped-density-plot` |
| `grouped-histogram` | `basic-cloud-rain` | `basic-raincloud` |

<a id="family-heatmaps"></a>

### Heatmaps · 13

*A wide matrix: feature names in column one, samples across the rest.*

<p align="center">
  <img src="gallery/heatmap-stacked-barplot/Rplot.png" width="340" alt="heatmap-stacked-barplot">
  <br>
  <sub>example output — <code>heatmap-stacked-barplot</code></sub>
</p>

| Heatmaps | | |
|:--:|:--:|:--:|
| `basic-heatmap` | `basic-annotated-heatmap` | `single-column-annotated-heatmap` |
| `triangular-clustered-heatmap` | `double-ring-heatmap` | `ring-heatmap` |
| `annotated-heatmap-barplot` | `heatmap-stacked-barplot` | `heatmap-importance-barplot` |
| `heatmap-annotated-scatter` | `correlation-heatmap` | `matrix-correlation-heatmap` |
| `clinical-correlation-heatmap` |  |  |

<a id="family-volcano-differential"></a>

### Volcano & differential · 4

*Differential-expression output — a gene column with logFC and a p-value or FDR.*

<p align="center">
  <img src="gallery/multigroup-volcano/Rplot.png" width="340" alt="multigroup-volcano">
  <br>
  <sub>example output — <code>multigroup-volcano</code></sub>
</p>

| Volcano & differential | | |
|:--:|:--:|:--:|
| `basic-volcano` | `annotated-volcano` | `multigroup-volcano` |
| `paired-differential-plot` |  |  |

<a id="family-correlation-networks"></a>

### Correlation & networks · 4

*A wide matrix of features; pairwise statistics are computed by the script.*

<p align="center">
  <img src="gallery/mantel-correlation/Rplot-01.png" width="340" alt="mantel-correlation">
  <br>
  <sub>example output — <code>mantel-correlation</code></sub>
</p>

| Correlation & networks | | |
|:--:|:--:|:--:|
| `correlation-circos` | `correlation-network` | `microbe-gene-correlation-network` |
| `mantel-correlation` |  |  |

<a id="family-enrichment"></a>

### Enrichment · 3

*Enrichment results — a term column with counts and a p-value or FDR.*

| Enrichment | | |
|:--:|:--:|:--:|
| `go-enrichment-circos` | `kegg-enrichment-circos` | `multi-gsea-enrichment` |

<a id="family-survival-clinical"></a>

### Survival & clinical · 8

*Clinical follow-up data: time, status, and the variable being tested.*

| Survival & clinical | | |
|:--:|:--:|:--:|
| `discrete-survival` | `continuous-survival` | `optimal-cutoff-survival` |
| `two-gene-survival` | `basic-forest` | `basic-nomogram` |
| `basic-roc` | `multi-metric-roc` |  |

<a id="family-lines-time-series"></a>

### Lines & time series · 9

*A time or ordered x column plus one or more numeric series.*

<p align="center">
  <img src="gallery/basic-time-series/Rplot01.png" width="340" alt="basic-time-series">
  <br>
  <sub>example output — <code>basic-time-series</code></sub>
</p>

| Lines & time series | | |
|:--:|:--:|:--:|
| `basic-lineplot` | `basic-smooth-line` | `styled-line-dot` |
| `basic-time-series` | `zoomed-linepoint` | `area-linepoint-errorbar` |
| `faceted-errorbar-linepoint` | `bar-scatter-line` | `triple-panel-scatter-bar-line` |

<a id="family-bubble-dot-lollipop"></a>

### Bubble, dot & lollipop · 10

*A long table of category, value and optional size, or a matrix for the annotated variants.*

<p align="center">
  <img src="gallery/basic-dot-errorbar/Rplot01.png" width="340" alt="basic-dot-errorbar">
  <br>
  <sub>example output — <code>basic-dot-errorbar</code></sub>
</p>

| Bubble, dot & lollipop | | |
|:--:|:--:|:--:|
| `basic-bubble` | `significance-bubble` | `basic-balloon` |
| `basic-balloonplot` | `marginal-grouped-bubble` | `paired-annotated-bubble` |
| `basic-lollipop` | `lollipop-dumbbell` | `basic-dot-errorbar` |
| `pod-plot-significance` |  |  |

<a id="family-circular-polar"></a>

### Circular & polar · 9

*A long category/value table, or a matrix for the ring variants.*

<p align="center">
  <img src="gallery/faceted-radar/Rplot03.png" width="340" alt="faceted-radar">
  <br>
  <sub>example output — <code>faceted-radar</code></sub>
</p>

| Circular & polar | | |
|:--:|:--:|:--:|
| `basic-ring-barplot` | `ring-barplot-significance` | `ring-barplot-stacked` |
| `ring-stacked-barplot` | `absolute-stacked-barplot-ring` | `basic-rose-chart` |
| `basic-radar` | `faceted-radar` | `basic-circle-packing` |

<a id="family-venn-sets-flows"></a>

### Venn, sets & flows · 14

*A set membership list per group, or a long table of source, target and value for the flow charts.*

<p align="center">
  <img src="gallery/annotated-sankey/preview.png" width="300" alt="annotated-sankey">
  &nbsp;&nbsp;
  <img src="gallery/basic-pie-ggplot2/Rplot.png" width="300" alt="basic-pie-ggplot2">
  <br>
  <sub>example output — <code>annotated-sankey</code> &nbsp;·&nbsp; <code>basic-pie-ggplot2</code></sub>
</p>

| Venn, sets & flows | | |
|:--:|:--:|:--:|
| `basic-venn` | `annotated-venn` | `proportional-venn` |
| `basic-upset` | `basic-sankey` | `annotated-sankey` |
| `basic-chord` | `basic-pie` | `basic-pie-ggplot2` |
| `donut-sunburst-ggplot2` | `donut-sunburst-piedonut` | `pie-overlay-bubble` |
| `basic-flower-petal` | `basic-parliament` |  |

<a id="family-trees-sequences"></a>

### Trees & sequences · 6

*A tree in Newick format, a sequence alignment, or a matrix with hierarchical clustering.*

<p align="center">
  <img src="gallery/semicircle-phylogenetic-tree/Rplot.png" width="300" alt="semicircle-phylogenetic-tree">
  &nbsp;&nbsp;
  <img src="gallery/basic-sequence-logo/Rplot01.png" width="300" alt="basic-sequence-logo">
  <br>
  <sub>example output — <code>semicircle-phylogenetic-tree</code> &nbsp;·&nbsp; <code>basic-sequence-logo</code></sub>
</p>

| Trees & sequences | | |
|:--:|:--:|:--:|
| `annotated-clustering-tree` | `composition-tree-barplot` | `annotated-tree-heatmap-barplot` |
| `semicircle-phylogenetic-tree` | `basic-sequence-alignment` | `basic-sequence-logo` |

<a id="family-maps"></a>

### Maps · 3

*Sample coordinates with a value to plot; the China map also needs its GeoJSON boundary file.*

<p align="center">
  <img src="gallery/china-map-scatter-barplot/Rplot.png" width="340" alt="china-map-scatter-barplot">
  <br>
  <sub>example output — <code>china-map-scatter-barplot</code></sub>
</p>

| Maps | | |
|:--:|:--:|:--:|
| `world-map-sampling-sites` | `world-map-pie-barplot` | `china-map-scatter-barplot` |

<a id="family-specialty"></a>

### Specialty · 7

*Varies by chart — see the note in each meta.json.*

<p align="center">
  <img src="gallery/basic-bump-chart/Rplot.png" width="340" alt="basic-bump-chart">
  <br>
  <sub>example output — <code>basic-bump-chart</code></sub>
</p>

| Specialty | | |
|:--:|:--:|:--:|
| `basic-manhattan` | `basic-waterfall` | `basic-wordcloud` |
| `basic-ternary` | `basic-bump-chart` | `basic-parallel-coordinates` |
| `grouped-3d-curve` |  |  |

---

## Hand it to an agent

RedBookR is a skill: the intended user is an agent. Point one at the repository
and it can read `SKILL.md`, build the environment, and start matching charts
against your data. Two files make the hand-off concrete:

- [`agent/README.md`](agent/README.md) — the operating guide: the loop, how to
  read each report, how to iterate without losing edits, and the constraints.
- [`agent/prompt.md`](agent/prompt.md) — a copy-paste brief for a new agent.

---

## Making changes

Rendering is the start of the work. Most of the time goes into layout:

| Ask | Change |
|---|---|
| different colours | `scale_fill_manual()` / `scale_color_manual()` |
| larger axis labels | `theme(axis.text = element_text(size = ...))` |
| more room | `--width` / `--height`, or the `pdf()` call in `code.R` |
| drop the legend | `theme(legend.position = "none")` |
| rotate x labels | `theme(axis.text.x = element_text(angle = 45, hjust = 1))` |
| swap the test | `geom_signif(test = "t.test")` → `"wilcox.test"` |
| PNG instead of PDF | replace `pdf()` with `png(..., res = 300)` |

Edit the copy under `runs/<run>/work/code.R` to change one figure. Re-run the
driver directly, because `render.py` restages `code.R` on every call:

```bash
.venv/Rscript.cmd scripts/run_chart.R "runs/<run>/work" code.R 8 6 figure.pdf   # Windows
.venv/Rscript.sh  scripts/run_chart.R "runs/<run>/work" code.R 8 6 figure.pdf   # Linux / macOS
```

Edit `gallery/<chart>/code.R` instead when the intent is to improve the
template for every future run.

---

## Setup

R is the one thing the skill cannot supply. Everything else installs itself.

<div align="center">
<table>
<tr><td align="center"><b>Windows</b><br><a href="https://cran.r-project.org/bin/windows/base/">cran.r-project.org</a></td>
<td align="center"><b>Debian / Ubuntu</b><br><code>sudo apt-get install -y r-base-dev</code></td>
<td align="center"><b>RHEL / Fedora</b><br><code>sudo dnf install -y R-devel</code></td>
<td align="center"><b>macOS</b><br><code>brew install r</code></td></tr>
</table>
</div>

R 4.4 or newer is recommended. R 4.2 works; CRAN builds binaries for recent
releases, so an older R compiles more from source.

The installer works in tiers, because package use across the gallery is
steeply skewed:

| Coverage | Packages | When |
|---:|---:|---|
| 80% | 5 | — |
| **90%** | **21** | **`--tier core` (default)** |
| 96% | 70 | `--tier common` |
| 100% | 93 | `--tier full` |

```bash
python env/setup_env.py --check          # what is missing, install nothing
python env/setup_env.py --tier core      # ~21 packages, covers ~90% of charts
python env/setup_env.py --chart basic-volcano   # only what one chart needs
```

The environment lands in `.venv/` and is called directly — there is nothing to
activate. It pins `R_HOME` and `R_LIBS_USER` to the project, so nothing leaks
into your own R installation. R packages contain compiled code: build the
environment on the machine that will render, not on another OS.

<details>
<summary>Linux binaries and system libraries</summary>

CRAN serves sources only on Linux, so a naive install compiles everything.
`setup_env.py` switches to Posit Package Manager, which serves Linux binaries
for the host's distribution codename, and falls back to source if P3M is
unreachable. To skip compilation needs on a map chart:

```bash
sudo apt-get install -y libgdal-dev libgeos-dev libproj-dev
```

To supply R and the system libraries together without sudo:

```bash
mamba create -n redbookr -c conda-forge r-base r-sf
```

</details>

---

<details>
<summary><strong>Under the hood</strong> — matching, contracts, and layout</summary>

### Matching weights

| Signal | Weight | Why |
|---|---:|---|
| Same table shape | 100–120 | The strongest predictor of whether a script can read the file at all |
| Column names already present | 25 each | The chart's own sample data is the best available spec |
| Semantic fit | 60–150 | `futime` + `fustat` means survival; `logFC` + `pvalue` means volcano |
| Extra input files needed | −12 each | More files means more that has to agree |

### Table shapes

| Shape | Layout | Typical example |
|---|---|---|
| `two-column` | identifier + measure | an edge list, a ranked count |
| `long` | grouping column + value column | group comparison, survival data |
| `matrix` | feature names down column one, samples across | expression matrix |
| `numeric-matrix` | all numeric | a plain matrix |
| `table` | anything else | composite figures |
| `builtin` | no input file; runs on an R demo dataset | must be adapted first |
| `undetected` | ships data, read pattern unclear | read `code.R` to confirm |
| `unknown` | not tabular | FASTA, GeoJSON, Newick |

### Graphics devices

Much of the library was written for RStudio, where a trailing bare
`ggplot(...)` renders in the Plots pane. Under `Rscript` that auto-print does
not happen, so `run_chart.R` opens a PDF when the script opens no device and
sources with `print.eval = TRUE`. Figures are checked for actual ink, not just
for a file existing.

### Repository layout

```
RedBookR/
├── gallery/              147 chart templates
│   └── <name>/
│       ├── code.R            runnable, relative paths, no setwd()
│       ├── meta.json         input contract, packages, data shape
│       ├── <data files>      sample data — also the format spec
│       └── <figure>          reference render
├── index.json            master list with every data contract
├── scripts/              runtime
│   ├── gallery.py        detect / match / show / list
│   ├── render.py         staging + execution + figure collection
│   └── run_chart.R       R driver: workdir, encoding, graphics device
├── env/                  environment build recipe
│   ├── setup_env.py      tiered installer
│   ├── package_tiers.json
│   └── linux_sysdeps.json
├── agent/                usage guide for agents
├── SKILL.md              agent-facing instructions
```

`.venv/` is absent by design: a prebuilt R library is platform-specific, so the
recipe travels and the binaries do not.

</details>

---

## License

MIT — see [LICENSE](LICENSE).

---

</div>

<div align="center">

## 医嘉SCI · bioedam.com

**医嘉SCI** — 科研绘图与生信分析公众号<br>
WeChat official account for scientific plotting &amp; bioinformatics

微信搜索「医嘉SCI」关注<br>
Search “医嘉SCI” on WeChat to follow

<br>

**[bioedam.com](https://bioedam.com)** — 免代码生信平台<br>
No-code bioinformatics platform

上传数据，完成分析、绘图与结果导出<br>
Upload your data — analysis, plotting, and export in one place

</div>
