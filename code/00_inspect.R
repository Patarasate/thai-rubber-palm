# Prints the layout of every raw Excel file, so the cleaning code can be
# written against what is actually there. Not part of run_all.R.

library(readxl)

for (path in list.files("data/raw", pattern = "^[^~].*\\.xlsx?$", full.names = TRUE)) {
  for (sheet in excel_sheets(path)) {
    cat("\n=====", basename(path), "| sheet:", sheet, "=====\n")
    # No header assumed: Thai government files often have title rows on top.
    raw <- suppressMessages(
      read_excel(path, sheet = sheet, col_names = FALSE, col_types = "text")
    )
    cat(nrow(raw), "rows,", ncol(raw), "columns\n")
    print(as.data.frame(head(raw[, seq_len(min(ncol(raw), 12))], 10)))
  }
}
