# Environment — build it on the target machine



```
python env/setup_env.py --tier core      # ~21 packages, covers ~90% of charts
python env/setup_env.py --tier common    # ~70 packages, covers ~96%
python env/setup_env.py --tier full      # all 93
python env/setup_env.py --chart basic-volcano   # only what that chart needs
python env/setup_env.py --check          # report only, install nothing
```

## Why the tiers are shaped the way they are

Package use across the 147 charts is steeply skewed. Measured from the charts'
own `library()` calls:

| Coverage | Packages needed |
|---------:|----------------:|
| 70% | 1 (`ggplot2`) |
| 80% | 5 |
| **90%** | **21** |
| 96% | 70 |
| 100% | 93 |

So a first install takes the 21 packages that cover about nine charts in ten.
The tail is 23 packages serving one or two charts each — installing those up
front costs far more than fetching one when the user actually picks that chart.

Ask the agent for `--tier full` if the user would rather have everything, but
it is a minutes-long install for charts most users never touch.

## What the environment looks like

```
.venv/
├── library/          R packages (R_LIBS_USER points here)
├── Rscript.cmd       Windows launcher   — pins R_HOME + R_LIBS_USER
├── Rscript.sh        POSIX launcher
└── env.json          what was installed, when, from which scope
```

Call it directly; there is nothing to activate:

```
.venv\Rscript.cmd  script.R          # Windows
.venv/Rscript.sh   script.R          # Linux / macOS
```

The launcher falls back to the system `Rscript` when no runtime has been
staged, so a host R installation works fine.

## Platform notes

**Windows.** R itself is required:
<https://cran.r-project.org/bin/windows/base/>. Packages come from CRAN's
binary builds, so no compiler is needed. Avoid `type="both"` — when a zip is
briefly missing from the mirror index R silently falls back to a source build,
which then fails without Rtools configured. `setup_env.py` uses `type="binary"`
for this reason.

**Linux.** `sudo apt-get install -y r-base-dev` (Debian/Ubuntu) or
`sudo dnf install -y R-devel` (RHEL/Fedora). CRAN ships **sources only** for
Linux, so a naive install compiles every package — ggplot2's dependency chain
alone takes minutes.

`setup_env.py` avoids that: on Linux it reads the distribution codename from
`/etc/os-release` and switches the repository to Posit Public Package Manager,
which serves **Linux binaries** for that exact release. The install then
downloads `.tar.gz` binaries instead of compiling. Nothing to pass:

```bash
python env/setup_env.py --tier core          # picks P3M <codename> automatically
python env/setup_env.py --chart basic-volcano
```

It probes P3M with a HEAD request first and falls back to CRAN source when the
host cannot reach it — so an offline or firewalled machine still works, just
slowly. Two overrides:

| Flag | Effect |
|---|---|
| `--source` | compile from source even when binaries exist (rarely wanted) |
| `--mirror URL` | use a specific repo; a non-P3M mirror on Linux means source |

If P3M is unreachable and you would rather not compile, either point `--mirror`
at a reachable binary repo or let conda supply R and every system library
together, no sudo needed:

```bash
mamba create -n redbookr -c conda-forge r-base r-sf
```

**macOS.** `brew install r`. CRAN binaries are used automatically.

### Linux system libraries

93 packages were checked against their `SystemRequirements`. **88 are pure R**
and install anywhere. Three name a required C/C++ library, and of those:

| Package | Needs | Tier | Notes |
|---------|-------|------|-------|
| `sf` | GDAL, GEOS, PROJ | rare | genuinely required — map charts only |
| `GGally` | openssl | common | usually already present |
| `igraph` | gmp, libxml2, glpk | common | all **optional** — no action needed |

If you hit a build error on a map chart:

```
sudo apt-get install -y libgdal-dev libgeos-dev libproj-dev
```

`env/linux_sysdeps.json` has the full list, generated from the packages'
DESCRIPTION files.

## Rebuilding

```
rm -rf .venv
python env/setup_env.py --tier core
```

The environment is entirely reproducible from `setup_env.py` and the tier file.
