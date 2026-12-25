# panel.csv:  province, year (CE), palm_rai, rubber_rai
# prices.csv: year (CE), palm_usd, rubber_usd

library(readxl)
library(dplyr)
library(tidyr)
library(readr)

source("code/checks.R")

read_area <- function(file_path, province_col, area_name) {
  df <- read_excel(file_path)
  df_subset <- df %>% 
    filter(item == "เนื้อที่ยืนต้น") %>% 
    select(c("year", province = all_of(province_col), "data")) %>% 
# year conversion from Buddhist years to CE
    mutate(year = year - 543) %>% 
# normalize column name for province
    rename("{area_name}" := data)
  return(df_subset)
}

palm_clean <- read_area("data/raw/oil_palm_production_province.xlsx", "province_name", "palm_rai")

rubber_clean <- read_area("data/raw/para_rubber_production_province.xlsx", "province", "rubber_rai")

# NA either means there is no recording of that crop in that province or that there was no crop planted in that province. Since we do not know which, these observations are dropped
merged_clean <- inner_join(palm_clean, rubber_clean, by = c("year", "province")) %>% drop_na()

# We focus in on provinces that have both crops and has observations from the years 1991 to 2024.
# This is to prevent averages from changing with the addition of new provinces without a change in observed provinces.
panel <- merged_clean %>% 
  filter(between(year, 1991, 2024)) %>% 
  group_by(province) %>% 
  filter(n() == 34) %>% 
  ungroup()


# ...23 is palm oil and ...55 is RSS3 rubber converted from $/kg to $/mt.
prices <- read_excel("data/raw/worldbank_prices_annual.xlsx", sheet = 2) %>% 
  slice(-c(1:5)) %>% 
  select(c("World Bank Commodity Price Data (The Pink Sheet)","...23", "...55")) %>% 
  rename(palm_usd = ...23,
         rubber_usd = ...55,
         year = "World Bank Commodity Price Data (The Pink Sheet)") %>% 
  slice(-(1:2)) %>% 
  mutate(across(everything(), as.numeric),
         rubber_usd = rubber_usd * 1000)

check_panel(panel)
stopifnot(nrow(panel) == 14 * 34)
check_prices(prices)

write_csv(panel, "data/clean/panel.csv")
write_csv(prices, "data/clean/prices.csv")
