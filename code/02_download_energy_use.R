# 02_download_energy_use.R
# -----------------------------------------------------------------------------
# Indicator : Energy use per capita (column `energy_per_capita`, kWh/person)
# Source    : Our World in Data, built on the Energy Institute Statistical
#             Review of World Energy (+ supplementary sources)
# URL       : https://github.com/owid/energy-data
# CSV       : https://raw.githubusercontent.com/owid/energy-data/master/owid-energy-data.csv
# Coverage  : ~80+ countries (those covered by the Statistical Review); current
#             through ~2025
# License   : Creative Commons BY 4.0 (OWID terms)
# Output    : data/raw/owid-energy-data.csv  (downloaded untouched as "raw")
#
# Note: We download the FULL OWID energy file unmodified. Subsetting to
# energy_per_capita / merging happens later in code/03_clean.R. Re-running this
# script re-downloads the latest OWID release.
# -----------------------------------------------------------------------------

url <- "https://raw.githubusercontent.com/owid/energy-data/master/owid-energy-data.csv"

out_dir <- file.path("data", "raw")
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
out_path <- file.path(out_dir, "owid-energy-data.csv")

# --- Download ----------------------------------------------------------------
cat("Downloading OWID energy data...\n")
download.file(url, destfile = out_path, mode = "wb", quiet = TRUE)

# --- Quick sanity check ------------------------------------------------------
dat <- read.csv(out_path, stringsAsFactors = FALSE)
cat("Downloaded:", out_path, "\n")
cat("Dimensions:", nrow(dat), "rows x", ncol(dat), "cols\n")
cat("Year range:", min(dat$year, na.rm = TRUE), "-", max(dat$year, na.rm = TRUE), "\n")
cat("Non-missing energy_per_capita observations:",
    sum(!is.na(dat$energy_per_capita)), "\n")

# --- Write provenance manifest -----------------------------------------------
# Record what was downloaded and when, so the exact file stays traceable even
# though the URL tracks the moving `master` branch. Regenerated on every run.
# Checksum is MD5 via base R (tools::md5sum) -- no extra package required.
prov_path <- file.path(out_dir, "owid-energy-data.PROVENANCE.txt")
prov <- c(
  "OWID energy data -- download provenance",
  paste("source_url    :", url),
  paste("downloaded_at :", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  paste("file          :", out_path),
  paste("size_bytes    :", file.size(out_path)),
  paste("n_rows        :", nrow(dat)),
  paste("n_cols        :", ncol(dat)),
  paste("md5           :", unname(tools::md5sum(out_path)))
)
writeLines(prov, prov_path)
cat("Wrote provenance:", prov_path, "\n")
