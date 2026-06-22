# 03_clean.R
# -----------------------------------------------------------------------------
# Purpose : Harmonize the two raw downloads into one tidy country-year panel.
# Reads   : data/raw/pwt1001_full.csv      (from 01_download_working_hours.R)
#           data/raw/owid-energy-data.csv  (from 02_download_energy_use.R)
# Writes  : data/processed/panel.csv
#
# Join key: ISO3 country code + year (PWT `isocode`, OWID `iso_code`).
# Design  : full (outer) join — keep all country-years for either indicator.
#           avh is available through 2019; energy_per_capita through 2025, so
#           many rows are populated for only one indicator. That is intentional.
# GDP     : real GDP per capita = rgdpe / pop (PWT). rgdpe is in millions of
#           2017 US$ and pop in millions, so the ratio is 2017 US$ per person.
#           Note rgdpe (hence gdp_pc) is only available through 2019.
# Uses base R only.
# -----------------------------------------------------------------------------

# --- PWT: working hours + GDP per capita -------------------------------------
pwt <- read.csv("data/raw/pwt1001_full.csv", stringsAsFactors = FALSE)
pwt <- pwt[, c("isocode", "country", "year", "avh", "rgdpe", "pop")]
pwt$gdp_pc <- pwt$rgdpe / pwt$pop          # real GDP per capita, 2017 US$
pwt$rgdpe <- NULL
pwt$pop <- NULL
names(pwt)[names(pwt) == "isocode"] <- "iso3"

# --- OWID: energy use per capita ---------------------------------------------
owid <- read.csv("data/raw/owid-energy-data.csv", stringsAsFactors = FALSE)
owid <- owid[, c("iso_code", "country", "year", "energy_per_capita")]
names(owid)[names(owid) == "iso_code"] <- "iso3"

# Drop OWID aggregates (World, regions, income groups). Real countries carry a
# standard 3-letter ISO code; OWID aggregates use blanks or "OWID_*" codes.
owid <- owid[grepl("^[A-Z]{3}$", owid$iso3), ]

# --- Merge on iso3 + year (full outer join) ----------------------------------
panel <- merge(
  pwt[, c("iso3", "year", "country", "avh", "gdp_pc")],
  owid[, c("iso3", "year", "country", "energy_per_capita")],
  by = c("iso3", "year"), all = TRUE, suffixes = c("_pwt", "_owid")
)

# Coalesce the two country-name columns into one.
panel$country <- ifelse(is.na(panel$country_pwt), panel$country_owid, panel$country_pwt)
panel$country_pwt <- NULL
panel$country_owid <- NULL

# Tidy column order and sort.
panel <- panel[, c("iso3", "country", "year", "avh", "energy_per_capita", "gdp_pc")]
panel <- panel[order(panel$iso3, panel$year), ]

# --- Write -------------------------------------------------------------------
dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
write.csv(panel, "data/processed/panel.csv", row.names = FALSE)

cat("Wrote data/processed/panel.csv\n")
cat("Rows:", nrow(panel), " Countries:", length(unique(panel$iso3)), "\n")
cat("Non-missing avh:", sum(!is.na(panel$avh)),
    " energy_per_capita:", sum(!is.na(panel$energy_per_capita)),
    " gdp_pc:", sum(!is.na(panel$gdp_pc)), "\n")
