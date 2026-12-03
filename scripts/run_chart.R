#!/usr/bin/env Rscript
# ---------------------------------------------------------------------------
# run_chart.R <workdir> [script] [width] [height] [outfile]
#
# Runs one gallery chart. The driver owns three things the templates don't:
#
#   * the working directory — templates use relative paths and carry no setwd()
#   * the source encoding, so non-ASCII labels survive a GBK host locale
#   * a graphics device, opened only when the script doesn't open one itself
#
# The third exists because most of the library was written for RStudio, where a
# trailing bare `ggplot(...)` renders in the Plots pane. Under Rscript the same
# script draws nothing and writes nothing, so the driver opens a PDF first and
# every figure it draws lands in the file.
#
# Exits 0 on success, 1 if the script raised, 2 on bad usage.
# ---------------------------------------------------------------------------

args <- commandArgs(trailingOnly = TRUE)

if (length(args) < 1L) {
  cat("usage: run_chart.R <workdir> [script] [width] [height] [outfile]\n",
      file = stderr())
  quit(status = 2L)
}

wd <- args[1L]
if (!dir.exists(wd)) {
  cat(sprintf("[run_chart] workdir does not exist: %s\n", wd), file = stderr())
  quit(status = 2L)
}
wd <- normalizePath(wd, mustWork = TRUE)

script <- if (length(args) >= 2L && nzchar(args[2L])) args[2L] else "code.R"
if (!file.exists(file.path(wd, script))) {
  cat(sprintf("[run_chart] script not found: %s\n", file.path(wd, script)),
      file = stderr())
  quit(status = 2L)
}

width   <- if (length(args) >= 3L) suppressWarnings(as.numeric(args[3L])) else NA_real_
height  <- if (length(args) >= 4L) suppressWarnings(as.numeric(args[4L])) else NA_real_
outfile <- if (length(args) >= 5L && nzchar(args[5L])) args[5L] else "figure.pdf"
if (is.na(width)  || width  <= 0) width  <- 8
if (is.na(height) || height <= 0) height <- 6

setwd(wd)
options(warn = 1L, encoding = "UTF-8")

src <- paste(readLines(file.path(wd, script), warn = FALSE, encoding = "UTF-8"),
             collapse = "\n")

# Match calls, not mentions, so a commented-out or quoted pdf() doesn't count.
device_call <- paste0("\\b(pdf|png|jpeg|jpg|tiff|bmp|svg|win\\.metafile|",
                      "cairo_pdf|quartz|X11|agg_png)\\s*\\(")
writes_own_file <- grepl(device_call, src, perl = TRUE) ||
                   grepl("\\bggsave\\s*\\(", src, perl = TRUE)

opened_by_us <- FALSE
if (!writes_own_file) {
  # onefile: a script that draws p1 then p2 means two pages, not one.
  pdf(file = outfile, width = width, height = height, onefile = TRUE)
  opened_by_us <- TRUE
}

# Source into the global environment. rms resolves options(datadist=) by name
# there, and model formulas capture the environment they were built in.
#
# print.eval is essential. source() evaluates expressions without auto-printing
# them — unlike the REPL, and unlike `Rscript file.R`. Most of this library ends
# with a bare `ggplot(...) + ...`, relying on exactly that auto-print, so without
# this the script runs cleanly and draws nothing at all. The failure is silent:
# the figure file exists, it is just blank.
status <- tryCatch({
  source(script, encoding = "UTF-8", echo = FALSE, local = FALSE,
         print.eval = TRUE)
  0L
}, error = function(e) {
  cat("\n[run_chart] ERROR: ", conditionMessage(e), "\n", sep = "", file = stderr())
  if (!is.null(conditionCall(e))) {
    cat("[run_chart] at: ", paste(deparse(conditionCall(e)), collapse = " "),
        "\n", sep = "", file = stderr())
  }
  1L
})

# Close only what we opened, and only if it is still open — templates often end
# with their own dev.off(), and a second one raises.
if (opened_by_us && dev.cur() > 1L) {
  try(dev.off(), silent = TRUE)
}

quit(save = "no", status = status)
