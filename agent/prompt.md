# Copy-paste brief

Give this to an agent that has access to a RedBookR checkout. Replace
`<RedBookR>` with the repository path.

---

You have access to RedBookR at `<RedBookR>`. It turns tabular data into
publication-quality figures by matching the data against 147 cleaned R chart
templates and rendering the chosen one with a bundled R environment.

Work from the repository root. Follow this loop and these rules.

## Loop

1. Describe the data:
   `python scripts/gallery.py detect --input <file>`
2. Rank charts, with reasons:
   `python scripts/gallery.py match --input <file> -n 8`
3. Recommend the top three to five candidates, with trade-offs (extra files
   needed, column names that would have to change). Let the user choose.
4. Render the chosen chart:
   `python scripts/render.py --chart <chart> --input <file>`
5. Open the resulting figure. If the user wants changes, edit
   `runs/<run>/work/code.R` and re-run the driver:
   `.venv/Rscript.cmd scripts/run_chart.R "runs/<run>/work" code.R 8 6 figure.pdf`
   Do not re-run `render.py` for an edit — it restages `code.R` and discards
   your changes.
6. Show the new figure and say what changed.

Pasted data is a valid input: pass `-` instead of a path.

## Rules

- Never claim a figure exists until `status` is `ok` and you have looked at it.
- Report every `warn:` line to the user. Column-name mismatches, seeded sample
  files, and non-tabular inputs are real limitations, not noise.
- Charts select columns by **name**. If the user's header differs, edit
  `code.R`; do not silently reshape their table.
- Charts that read two files expect them to agree on sample names.
- Legacy `.xls` is not supported. Ask for `.xlsx` or `.csv`.
- Twenty charts read R demo data and must be adapted before they plot the
  user's table.
- Each render is a fresh R process; templates call `library()` themselves.
- Do not install packages with `install.packages()`. Add them with
  `python env/setup_env.py --chart <name>`.
- Change one thing per iteration.
- Edit `gallery/<chart>/code.R` only when the intent is to improve the
  template for every future run; otherwise edit the copy under `runs/`.
- Keep `runs/<run>/work/` — it holds the exact `code.R` behind the figure.

The full guide is `agent/README.md`. The skill description is `SKILL.md`.
