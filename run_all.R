# Rebuilds every output from the raw files. Run from the project root.

packages <- c("readxl", "dplyr", "tidyr", "ggplot2", "readr", "fixest")
missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing) > 0) {
  stop("Install these packages first: ", paste(missing, collapse = ", "))
}

raw_files <- file.path("data/raw", c(
  "oil_palm_production_province.xlsx",
  "para_rubber_production_province.xlsx",
  "worldbank_prices_annual.xlsx"
))
absent <- raw_files[!file.exists(raw_files)]
if (length(absent) > 0) {
  stop("Missing raw files (see data/raw/README.md):\n  ", paste(absent, collapse = "\n  "))
}

source("code/01_clean.R")
source("code/02_figure.R")
source("code/03_regression.R")

writeLines(capture.output(sessionInfo()), "output/session_info.txt")
message("Done. See output/.")
