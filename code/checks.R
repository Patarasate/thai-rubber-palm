# Checks on the cleaned data. Each one stops the build with a message
# that says what is wrong.

check_panel <- function(panel) {
  needed <- c("province", "year", "palm_rai", "rubber_rai")
  absent <- setdiff(needed, names(panel))
  if (length(absent) > 0) stop("Panel is missing columns: ", paste(absent, collapse = ", "))

  if (anyNA(panel$province) || anyNA(panel$year)) stop("Province and year cannot be missing.")

  if (anyDuplicated(panel[c("province", "year")]) > 0) {
    stop("Some province-years appear more than once.")
  }

  # Thai files use Buddhist Era years, which are 543 ahead.
  if (any(panel$year > 2100)) stop("Years look like Buddhist Era. Subtract 543.")

  # National and regional totals sit in the same column as provinces.
  totals <- grepl("รวม|ประเทศ|^ภาค|^เหนือ$|^กลาง$|^ใต้$|ตะวันออกเฉียงเหนือ", panel$province)
  if (any(totals)) {
    stop("These look like totals, not provinces: ",
         paste(unique(panel$province[totals]), collapse = ", "))
  }

  if (length(unique(panel$province)) > 77) {
    stop("More than 77 provinces. Check for spelling variants or stray spaces.")
  }

  areas <- c(panel$palm_rai, panel$rubber_rai)
  if (!is.numeric(areas)) stop("Areas must be numeric.")
  if (any(areas < 0, na.rm = TRUE)) stop("Areas cannot be negative.")

  invisible(panel)
}

check_prices <- function(prices) {
  needed <- c("year", "palm_usd", "rubber_usd")
  absent <- setdiff(needed, names(prices))
  if (length(absent) > 0) stop("Prices are missing columns: ", paste(absent, collapse = ", "))
  if (!all(vapply(prices[needed], is.numeric, logical(1)))) {
    stop("Year and prices must be numeric. Check for unit rows read as data.")
  }
  if (anyDuplicated(prices$year) > 0) stop("Some years appear more than once in prices.")
  if (anyNA(prices) || any(prices$palm_usd <= 0) || any(prices$rubber_usd <= 0)) {
    stop("Prices must be present and positive.")
  }
  invisible(prices)
}
