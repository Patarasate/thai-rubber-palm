# Figure 1: palm's share of rubber + palm area, against the relative price.

library(dplyr)
library(ggplot2)
library(readr)
library(tidyr)

panel  <- read_csv("data/clean/panel.csv", show_col_types = FALSE)
prices <- read_csv("data/clean/prices.csv", show_col_types = FALSE)

panel_ratio <- panel %>% 
  group_by(year) %>% 
  summarise(palm_rai = sum(palm_rai),
            rubber_rai = sum(rubber_rai)) %>% 
  mutate(palm_ratio = palm_rai/(palm_rai + rubber_rai))

prices_ratio <- prices %>% 
  filter(between(year, 1991, 2024)) %>% 
  arrange(year) %>% 
  mutate(price_ratio = palm_usd/rubber_usd,
         price_index = price_ratio/first(price_ratio))

figure_data <- panel_ratio %>% 
  inner_join(prices_ratio, by = "year") %>% 
  select(year, palm_ratio, price_index) %>% 
  pivot_longer(-year, names_to = "series", values_to = "value")

panel_titles <- c(
  palm_ratio  = "Palm share of total area",
  price_index = "Palm price relative to rubber (year 1991 normalized to 1)"
)

figure_1 <- ggplot(figure_data, aes(x = year, y = value)) +
  geom_line() +
  geom_vline(xintercept = 2005, linetype = "dashed") +
  facet_wrap(~ series, ncol = 1, scales = "free_y",
             labeller = as_labeller(panel_titles)) +
  labs(x = "Year", y = NULL,
       caption = "Dashed line: recorded rubber area jumps in 2005.") +
  theme_minimal()

ggsave("output/figures/figure_1.png", figure_1, width = 7, height = 5, dpi = 300, bg = "white")
 