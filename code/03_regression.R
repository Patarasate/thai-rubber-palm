#   change in share(p, t) = b * exposure(p) * log relative price(t - 1)
#                           + province effects + year effects + error
#
# Year effects absorb the price itself, since every province faces the same world price. Only the interaction with exposure is identified.

library(dplyr)
library(readr)
library(fixest)

panel  <- read_csv("data/clean/panel.csv", show_col_types = FALSE)
prices <- read_csv("data/clean/prices.csv", show_col_types = FALSE)

shares <- panel %>% 
  arrange(province, year) %>% 
  group_by(province) %>% 
  mutate(share        = palm_rai / (palm_rai + rubber_rai),
         share_change = share - lag(share)) %>% 
  ungroup()


# create exposure to measure how much a province is "exposed" to palm compared to rubber
# to do this, we use 1991 to 1993 which is before the regression starts
exposure <- shares %>% 
  filter(between(year, 1991, 1993)) %>% 
  group_by(province) %>% 
  summarise(exposure = mean(share))


# establish relative price lagged by 1 year 
price_lag <- prices %>% 
  arrange(year) %>% 
  mutate(log_price_lag = lag(log(palm_usd / rubber_usd))) %>% 
  select(year, log_price_lag)

reg_data <- shares %>% 
  inner_join(exposure, by = "province") %>% 
  inner_join(price_lag, by = "year") %>% 
# drop 2005 since the recorded rubber area went up by around 25% nationwide. This seems more like a change in measurement policy than actual planting.
  filter(year >= 1994, year != 2005)


model <- feols(
  share_change ~ exposure:log_price_lag | province + year,
  data    = reg_data,
  cluster = ~province
)

# Extra yearly growth in palm share (percentage points) in province A
# compared to B, when the relative price is multiplied by price_multiple
extra_growth <- function(province_a, province_b, price_multiple = 2) {
  exposure_a <- exposure$exposure[exposure$province == province_a]
  exposure_b <- exposure$exposure[exposure$province == province_b]
  100 * unname(coef(model)) * log(price_multiple) * (exposure_a - exposure_b)
}

# Krabi vs Yala: 0.32
print(extra_growth("กระบี่", "ยะลา")) 

etable(model, file = "output/tables/table_1.tex", replace = TRUE)
print(etable(model))
