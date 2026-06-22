# 01_download_working_hours.R
# -----------------------------------------------------------------------------
# Indicator : Average annual hours worked per worker (variable `avh`)
# Source    : Penn World Table (PWT) 10.01, via the `pwt10` R package
# URL       : https://www.rug.nl/ggdc/productivity/pwt/
# Coverage  : ~180 countries; `avh` available through ~2019
# License   : Creative Commons BY 4.0 (PWT terms)
# Output    : data/raw/pwt1001_full.csv  (full table, saved untouched as "raw")
#
# Note: PWT is a curated dataset shipped inside the package. We write the FULL
# table to data/raw/ unmodified; all subsetting/cleaning happens later in
# code/03_clean.R. Re-running this script reproduces the raw snapshot.
# -----------------------------------------------------------------------------

# --- Install package if missing (one-time) -----------------------------------
if (!requireNamespace("pwt10", quietly = TRUE)) {
  install.packages("pwt10", repos = "https://cloud.r-project.org")
}

library(pwt10)

# --- Load the PWT 10.01 table ------------------------------------------------
data("pwt10.01", package = "pwt10")
pwt <- pwt10.01

cat("PWT 10.01 dimensions:", nrow(pwt), "rows x", ncol(pwt), "cols\n")
cat("Year range:", min(pwt$year, na.rm = TRUE), "-", max(pwt$year, na.rm = TRUE), "\n")
cat("Non-missing avh observations:", sum(!is.na(pwt$avh)), "\n")

# --- Write raw snapshot ------------------------------------------------------
out_dir <- file.path("data", "raw")
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
out_path <- file.path(out_dir, "pwt1001_full.csv")
write.csv(pwt, out_path, row.names = FALSE)

cat("Wrote:", out_path, "\n")


