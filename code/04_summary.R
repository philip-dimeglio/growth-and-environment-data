# 04_summary.R
# -----------------------------------------------------------------------------
# Purpose : Build a small summary-statistics table, one row per indicator.
# Reads   : data/processed/panel.csv   (from 03_clean.R)
# Writes  : output/tables/summary_stats.csv
#           output/tables/summary_stats.md   (same table, for the README)
#
# Two distinct years appear in the table, on purpose:
#  - latest_year      : each indicator's own most recent year with data
#                       (descriptive stats: n, min, median, max).
#  - corr_year        : latest year where the indicator AND real GDP per capita
#                       are both observed. PWT GDP ends in 2019, so this is 2019
#                       for both indicators. The GDP correlation is computed
#                       there (computing it at energy's 2025 latest year would
#                       yield NA, since GDP is unavailable then).
# Uses base R only.
# -----------------------------------------------------------------------------

panel <- read.csv("data/processed/panel.csv", stringsAsFactors = FALSE)

summarize_indicator <- function(df, var) {
  # Descriptives at the indicator's own latest available year.
  has_var    <- df[!is.na(df[[var]]), ]
  latest_year <- max(has_var$year)
  v_latest    <- has_var[[var]][has_var$year == latest_year]

  # Correlation with log GDP per capita at the latest year both are observed.
  both <- df[!is.na(df[[var]]) & !is.na(df$gdp_pc) & df$gdp_pc > 0, ]
  corr_year <- max(both$year)
  cy <- both[both$year == corr_year, ]
  corr <- cor(cy[[var]], log(cy$gdp_pc))

  data.frame(
    indicator      = var,
    latest_year    = latest_year,
    n_countries    = length(v_latest),
    min            = round(min(v_latest), 1),
    median         = round(median(v_latest), 1),
    max            = round(max(v_latest), 1),
    corr_year      = corr_year,
    n_corr         = nrow(cy),
    corr_log_gdppc = round(corr, 3),
    stringsAsFactors = FALSE
  )
}

tab <- rbind(
  summarize_indicator(panel, "avh"),
  summarize_indicator(panel, "energy_per_capita")
)

# Friendly labels.
tab$indicator <- c(
  avh               = "Avg. annual working hours (hrs/yr)",
  energy_per_capita = "Energy use per capita (kWh)"
)[tab$indicator]

# --- Write CSV ---------------------------------------------------------------
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)
write.csv(tab, "output/tables/summary_stats.csv", row.names = FALSE)

# --- Write a Markdown copy for the README ------------------------------------
md <- c(
  "| Indicator | Latest yr | N | Min | Median | Max | Corr yr | N (corr) | Corr w/ log GDP pc |",
  "|---|---|---|---|---|---|---|---|---|",
  apply(tab, 1, function(r) {
    paste0("| ", paste(trimws(r), collapse = " | "), " |")
  })
)
writeLines(md, "output/tables/summary_stats.md")

cat("Wrote output/tables/summary_stats.csv and .md\n\n")
print(tab, row.names = FALSE)
