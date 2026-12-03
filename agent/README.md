# RedBookR — agent operating guide

RedBookR turns a tabular dataset into a publication-quality figure by choosing
from 147 ready-to-run R chart templates. This file is the operational contract:
what to run, how to read the result, and how to iterate without losing work.

Run every command from the repository root — the folder that contains
`gallery/`, `scripts/`, `env/`, `SKILL.md`, and this `agent/` folder.

---

## 1. Before the first chart

The R environment is per machine and per OS. Check it once:

```bash
python env/setup_env.py --check
```

If packages are missing, build the default tier:

```bash
python env/setup_env.py --tier core     # ~21 packages, ~90% of the library
```

Add only what a chosen chart needs, rather than installing everything:

```bash
python env/setup_env.py --chart basic-volcano
```

Do **not** copy `.venv/` between machines or operating systems: R packages
contain compiled code. Rebuild it where the render will run.

---

## 2. The loop

```bash
python scripts/gallery.py detect --input data.xlsx
python scripts/gallery.py match  --input data.xlsx -n 8
python scripts/render.py --chart <chart-name> --input data.xlsx
```

Pasted text is an input too — pass `-` to read from stdin:

```bash
python scripts/gallery.py match --input - -n 5
```

`detect` describes the table. `match` ranks templates and explains each score.
`render` runs one template against the data and collects its figures under
`runs/<timestamp>_<chart>/figures/`. The staged work directory
(`runs/<run>/work/`) is kept: it holds the exact `code.R` that produced the
figure, the data written for it, and any auxiliary files.

Use `--json` on any command when you need to parse the result.

---

## 3. Reading `detect`

```
=== Sheet (excel) ===
  rows          : 60
  columns       : 4
  shape         : matrix
  semantic      : differential-expression, wide-matrix
  column roles  :
      gene                   text     gene_id
      logFC                  numeric  fold_change
      pvalue                 numeric  significance
      padj                   numeric  significance
```

- **shape** is the layout the templates compare against.
- **semantic** is inferred from column names and steers the ranking.
- **column roles** shows what each column looks like it means.

---

## 4. Choosing the chart

Present the top three to five candidates with their trade-offs — input files
needed, column names that would have to change — and let the user choose. The
ranking is a suggestion, not a verdict.

| Data signals | Charts steered toward |
|---|---|
| `futime` + `fustat`, or `time` + `status` | survival curves |
| `logFC` + `pvalue` / `padj` | volcano plots |
| `term` / `pathway` + `pvalue` | GO, KEGG, GSEA enrichment |
| `HR` / `OR` + `lower` / `upper` | forest plots |
| `TPR` / `FPR` / `AUC` | ROC curves |
| a grouping column plus a value column | box, violin, bar, scatter |
| feature names down column one, samples across | heatmaps, correlation, circos |

Table shapes:

| Shape | Layout | Example |
|---|---|---|
| `two-column` | identifier + measure | edge list, ranked count |
| `long` | grouping column + value column | group comparison, survival |
| `matrix` | features down column one, samples across | expression matrix |
| `numeric-matrix` | all numeric | a plain matrix |
| `table` | anything else | composite figures |
| `builtin` | reads no file; uses an R demo dataset | must be adapted first |
| `undetected` | ships data, read pattern unclear | read `code.R` to confirm |
| `unknown` | not tabular | FASTA, GeoJSON, Newick |

The last three cannot take the user's table as-is. `render.py` flags them; if
one is chosen anyway, `code.R` has to be rewritten first.

---

## 5. Reading the render report

```
chart   : basic-volcano
status  : ok  (2.2s, exit 0)
data    : input.txt  <- user table
figure  : runs/20261203-1200_basic-volcano/figures/vol.pdf
```

| Status | Meaning | What to do |
|---|---|---|
| `ok` | exit 0 and at least one figure written | show the figure |
| `no-figure` | the script ran but drew nothing | usually a column-name mismatch — read `code.R` |
| `failed` | the R script raised | read `stderr_tail` |

Always pass `warn:` lines on to the user. The important ones:

- **column names share nothing** — the script selects columns by name; edit
  `code.R` to match the user's header instead of reshaping the table.
- **chart also reads `<file>`** — a second file was seeded from the sample;
  the user's equivalent must agree with it on sample or feature names.
- **non-tabular inputs left as samples** — a map GeoJSON, FASTA, or tree was
  not replaced; supply a compatible file.
- **reads no data file** — a `builtin` chart was chosen and must be adapted.

`render.py` opens a PDF itself only when the template opens no device. In that
case `--width` / `--height` (inches) control the size. If the template opens
its own `pdf()` or `png()`, its dimensions win — change them in `code.R`.

---

## 6. Iterating without losing edits

Rendering is the start of the work, not the end. For every change:

1. Edit `runs/<run>/work/code.R` (not the gallery template).
2. Re-run the driver directly.
3. Show the new figure and state what changed.

**`render.py` restages `code.R` from the gallery on every call**, so re-running
it discards edits. Run the driver instead:

```bash
# Windows (PowerShell / CMD)
.venv\Rscript.cmd scripts\run_chart.R "runs\<run>\work" code.R 8 6 figure.pdf

# Linux / macOS
.venv/Rscript.sh scripts/run_chart.R "runs/<run>/work" code.R 8 6 figure.pdf
```

`run_chart.R` changes into the work directory, sources `code.R` as UTF-8, and
opens a PDF only if the script does not. The output (`figure.pdf`, or whatever
the script writes) lands inside the work directory. Copy it to
`runs/<run>/figures/` if you want the layout to stay uniform.

Common changes:

| Request | Where to change it |
|---|---|
| Colours | `values` in `scale_fill_manual()` / `scale_color_manual()` |
| Font sizes | `theme(axis.text = element_text(size = ...))`, `base_size` |
| More room | the `pdf(file = ..., width =, height =)` call |
| Drop the legend | `theme(legend.position = "none")` |
| Overlapping labels | `theme(axis.text.x = element_text(angle = 45, hjust = 1))` |
| Different test | `geom_signif(test = "t.test")` → `"wilcox.test"` |
| PNG instead of PDF | replace `pdf(...)` with `png(..., res = 300)`, keep `dev.off()` paired |

Change one thing at a time so a regression has an obvious cause. Edit
`gallery/<chart>/code.R` only when the intent is to improve the template for
every future run.

---

## 7. Data contracts

`gallery/<chart>/meta.json` records the input contract: shape, files read, and
the sample column names. This is what decides whether a chart can read a table
at all. Scripts select columns **by name**, so a table using different names
needs the script edited, not the table reshaped.

Charts that read two files (an expression matrix plus a clinical annotation,
for example) expect them to agree on sample names; otherwise the join returns
nothing and the figure comes out empty.

---

## 8. Known constraints

- **Legacy `.xls` is unsupported.** Ask for a re-save as `.xlsx` or `.csv`.
  (The file may be tab-separated text with an `.xls` name — read it as `.tsv`
  after checking.)
- **20 charts run on R demo data.** Their scripts never open an input file;
  they must be adapted before they can plot the user's data.
- **Some charts need a hand-written rectangle or a closer read** of `code.R`
  before they accept real data.
- **Each render is a separate R process**, so package state cannot leak
  between charts. Templates call `library()` themselves.
- **ggplot2 3.5.x is the supported line.** If a chart fails after a package
  upgrade, check the ggplot2 version before the template code.
- **`ggcor` is not on CRAN.** Install it from GitHub or skip
  `mantel-correlation`.
- **Never install packages with `install.packages()`** in a chart script. Add
  them with `python env/setup_env.py --chart <name>`.

---

## 9. Final check

Before you report back:

- [ ] `status` was `ok` on the last render.
- [ ] You actually opened the figure and it is not blank or clipped.
- [ ] `warn:` lines were passed on, not swallowed.
- [ ] You know whether the figure used the user's data or seeded sample data.
- [ ] The work directory with the final `code.R` is still in place.

Never describe a change that has not been rendered.

---

## 10. Command reference

| Command | Does |
|---|---|
| `python env/setup_env.py --check` | report missing packages |
| `python env/setup_env.py --tier core` | install the default tier |
| `python env/setup_env.py --chart <name>` | install one chart's packages |
| `python scripts/gallery.py detect --input <f>` | describe a table |
| `python scripts/gallery.py match --input <f> -n 8` | rank charts with reasons |
| `python scripts/gallery.py show --name <chart>` | print one gallery entry |
| `python scripts/gallery.py list --shape long` | list charts by shape |
| `python scripts/render.py --chart <c> --input <f>` | render one chart |
| `python scripts/render.py --chart <c> --input <f> --json` | machine-readable report |
| `.venv/Rscript.cmd scripts/run_chart.R <workdir>` | re-run edited `code.R` |

A copy-paste brief for handing this skill to another agent is in
[`prompt.md`](prompt.md).
