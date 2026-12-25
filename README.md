# Do Thai farmers switch from rubber to oil palm when prices move?

When palm's price doubles relative to rubber, palm's share grows about 0.3 percentage points more per year in Krabi than in Yala, but the estimate is not statistically significant at the 5% level (p=0.086). As such, the results are suggestive, not conclusive.

![Figure 1](output/figures/figure_1.png)

## Why this question

For any farmer, one of the fundamental questions that need to be answered is what crops to grow and when. My family has a farm in the southern parts of Thailand and we have been growing both palm trees for oil and rubber trees for rubber for decades. This project uses real data to investigate the proportion of rubber and palm trees in relation to their respective commodity prices. 

## Data

Planted area by province from Thailand's Office of Agricultural Economics, and world prices from the World Bank. Sources and links are in [`data/raw/README.md`](data/raw/README.md).

The sample is the 14 provinces that report both crops every year from 1991 to 2024. In 2024 they held 88% of Thailand's oil palm area and 56% of its rubber area.

## Method

I regress the yearly change in palm's share of rubber and palm area on last year's relative price, interacted with each province's early palm share. Province and year fixed effects are included, and standard errors are clustered by province.

## Results

|                                           | Change in palm share |
| ----------------------------------------- | -------------------- |
| Exposure × log relative price (last year) | 0.0083               |
| Standard error, clustered by province     | (0.0045)             |
| p-value                                   | 0.086                |
| Observations                              | 420                  |
## What this does not show

- The estimate is not a clean causal effect. Replanting subsidies and biodiesel policy moved over the same period.
- Thailand is a major rubber producer, so the rubber price partly reflects Thai supply.
- Both crops are trees that take years to mature, so a one-year lag misses slower responses.
- There are only 14 provinces, so the clustered standard errors are likely too small.
- Recorded rubber area jumps 25% nationally in 2005, which looks like a change in measurement. I drop the 2004 to 2005 change.
- Leaving out Nakhon Si Thammarat lowers the estimate from 0.0083 to 0.0050 (p = 0.17), so one province drives a good part of the result.

## How to run it

1. Open `thai-rubber-palm.Rproj` in RStudio.
2. Install the packages: `install.packages(c("readxl", "dplyr", "tidyr", "ggplot2", "readr", "fixest"))`
3. Run `source("run_all.R")`.

| File | What it does |
|---|---|
| `code/00_inspect.R` | Prints the layout of the raw files |
| `code/01_clean.R` | Builds the province-year panel |
| `code/02_figure.R` | Makes Figure 1 |
| `code/03_regression.R` | Estimates Table 1 |
| `code/checks.R` | Stops the build if the cleaned data looks wrong |

## Use of AI

The project structure, `run_all.R`, `00_inspect.R` and `checks.R` were drafted with Claude. I wrote the cleaning, figure and regression code with some debugging from Claude, including some code it suggested. I ran and checked all of it.
