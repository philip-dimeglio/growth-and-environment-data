# Growth and Environment: Country-Level Stylized Facts

Author: Philip D.
Last updated: 2026-06-22

## Overview

This repository assembles a small, reproducible panel of country-level indicators to
explore stylized facts about economic growth and the environment. It currently covers
two indicators:

| Indicator | Category | Definition (short) | Units |
|---|---|---|---|
| Average annual working hours per worker | Growth (leisure) | Mean hours actually worked per employed person per year | hours/year |
| Energy use per capita | Environment | Primary energy consumption per person | kWh per capita |

The goal is to download the data from authoritative sources, harmonize it into a tidy
country–year panel, and produce summary statistics. Raw downloads are treated as
read-only; all transformations happen in code.

## Data Availability and Provenance

Data are pulled programmatically by the scripts in `code/` (see below) and land
untouched in `data/raw/`.

| Indicator | Source | URL | Indicator code | Latest year | Coverage | Access date | Vintage/Version | License |
|---|---|---|---|---|---|---|---|---|
| Avg. annual working hours | Penn World Table, via R package `pwt10` | https://www.rug.nl/ggdc/productivity/pwt/ | `avh` | 2019 | ~180 countries; 3,492 non-missing `avh` obs, 1950–2019 | 2026-06-15 | PWT 10.01 | CC BY 4.0 |
| Energy use per capita | Our World in Data (Energy Institute *Statistical Review of World Energy*) | https://github.com/owid/energy-data | `energy_per_capita` (kWh/person) | 2024 | ~80 countries in latest year; 10,298 country-year obs after dropping aggregates | 2026-06-22 | OWID `master` @ commit `e7897aed` (2026-04-27) | CC BY 4.0 |

**Notes / caveats**
- PWT `avh` ends in **2019**; OWID `energy_per_capita` is populated through **2024**
  (the file includes 2025 rows, but that column is still blank there). The two
  indicators therefore have different latest years — handled in cleaning (report each
  at its own latest year, and use a common year for any cross-indicator correlation).
- The commonly cited World Bank WDI series `EG.USE.PCAP.KG.OE` (kg oil-equiv. per
  capita) is **discontinued (~2014)** and was deliberately *not* used; OWID is current.
- The OWID CSV tracks the repo's `master` branch, so re-running `02` fetches the latest
  release. Pin a commit/version if you need a frozen snapshot.

### Data access log (OWID energy)

Because the OWID URL tracks the moving `master` branch, the exact file is pinned below.
`02_download_energy_use.R` regenerates a machine-readable record at
`data/raw/owid-energy-data.PROVENANCE.txt` (download timestamp, size, dimensions, MD5)
on every run; the table here adds the upstream commit and SHA-256.

| Field | Value |
|---|---|
| Source URL | `https://raw.githubusercontent.com/owid/energy-data/master/owid-energy-data.csv` |
| Upstream commit | `e7897aed55b514b8d16e0a3d8f1518789ac3de31` (2026-04-27) |
| Downloaded (last verified) | 2026-06-22 |
| File size | 9,229,369 bytes |
| Dimensions | 23,377 rows × 130 cols |
| SHA-256 | `266f2e2baad7975351bc9bb4aa061d22b1da9fe4c47d51d2ac6071e01e171f76` |
| MD5 | `15cc34e92a38566901184cfd9df2ffee` |

Re-downloads on 2026-06-15 and 2026-06-22 produced an identical SHA-256, confirming the
file is unchanged upstream since commit `e7897aed`.

## Repository Structure

```text
growth-and-environment-data/
├── code/                # scripts that pull, clean, and summarize data
├── data/
│   ├── raw/             # read-only downloads, never hand-edited
│   └── processed/       # tidy country–year panels, rebuilt from code
├── output/
│   ├── tables/          # summary-statistics tables
│   └── figures/         # plots (optional)
└── README.md
```

## Software and Package Requirements

- R 4.6.0
- Packages: `pwt10` (working-hours data; auto-installed by `01` if missing). The
  energy script `02` uses only base R (`utils::download.file`).
- Internet connection required (both scripts fetch data at runtime).

## Instructions to Replicate

**Set the working directory to the project root (`growth-and-environment-data/`) before
running.** All paths in the scripts are relative to the root (e.g. `data/raw/`), so
running from anywhere else (such as the `code/` folder) will read/write the wrong
location and create stray `data/`/`output/` folders. From a terminal:

```bash
cd /path/to/growth-and-environment-data    # the project root; check with `pwd`
Rscript code/01_download_working_hours.R
Rscript code/02_download_energy_use.R
Rscript code/03_clean.R
Rscript code/04_summary.R
```

In RStudio, set the working directory to the project root (Session ▸ Set Working
Directory ▸ Choose Directory…), **not** to the script's `code/` folder.

Run scripts in `code/` from the repo root, in the following order:

| Order | Script | Purpose | Reads | Writes |
|---|---|---|---|---|
| 1 | `code/01_download_working_hours.R` | Download full PWT 10.01 table (via `pwt10`) | `pwt10` package | `data/raw/pwt1001_full.csv` |
| 2 | `code/02_download_energy_use.R` | Download full OWID energy dataset | OWID CSV (URL) | `data/raw/owid-energy-data.csv` |
| 3 | `code/03_clean.R` | Merge into a tidy country–year panel (join on ISO3 + year) | `data/raw/` | `data/processed/panel.csv` |
| 4 | `code/04_summary.R` | Build per-indicator summary-statistics table | `data/processed/panel.csv` | `output/tables/summary_stats.csv`, `.md` |

All four scripts are written and tested (run top to bottom from the repo root).

## Results: Summary Statistics

Produced by `04_summary.R` (see `output/tables/summary_stats.csv`). Descriptive stats are
at each indicator's own latest available year; the GDP correlation is at the latest year
both the indicator and PWT real GDP per capita are observed (2019).

| Indicator | Latest yr | N | Min | Median | Max | Corr yr | N (corr) | Corr w/ log GDP pc |
|---|---|---|---|---|---|---|---|---|
| Avg. annual working hours (hrs/yr) | 2019 | 66 | 1380.6 | 1818.3 | 2474.9 | 2019 | 66 | −0.620 |
| Energy use per capita (kWh) | 2024 | 79 | 3048.3 | 32832.5 | 214520.3 | 2019 | 180 | 0.661 |

Both correlations have the expected sign: richer countries work fewer hours
(−0.62) and use more energy per person (+0.66).

## Data Dictionary

Variables in `data/processed/panel.csv`:

| Variable | Definition | Units | Source |
|---|---|---|---|
| `iso3` | ISO 3166-1 alpha-3 country code (join key) | code | PWT / OWID |
| `country` | Country name | text | PWT (fallback OWID) |
| `year` | Calendar year | year | PWT / OWID |
| `avh` | Average annual hours worked per worker | hours/year | PWT 10.01 (`avh`) |
| `energy_per_capita` | Primary energy consumption per capita | kWh/person | OWID (`energy_per_capita`) |
| `gdp_pc` | Real GDP per capita (`rgdpe`/`pop`); available through 2019 | 2017 US\$ | PWT 10.01 |

## License

This repository mixes original code with redistributed third-party data, which carry
different licenses:

- **Code** (everything in `code/`, plus the README and scaffolding): MIT License — see
  [`LICENSE`](LICENSE). Copyright (c) 2026 Philip DiMeglio.
- **Data** (the files in `data/`): retain their original licenses, both Creative Commons
  Attribution 4.0 International (CC BY 4.0):
  - Penn World Table 10.01 (`data/raw/pwt1001_full.csv`) — Feenstra, Inklaar & Timmer
    (2015), "The Next Generation of the Penn World Table," *American Economic Review*
    105(10): 3150–3182; obtained via the `pwt10` R package. CC BY 4.0.
  - Our World in Data energy dataset (`data/raw/owid-energy-data.csv`), built on the
    Energy Institute *Statistical Review of World Energy*. CC BY 4.0.

CC BY 4.0 permits reuse and redistribution **with attribution**; cite the sources in the
provenance table above when using the data. The MIT license applies only to the code, not
to the underlying data.
