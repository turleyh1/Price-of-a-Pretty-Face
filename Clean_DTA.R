# clean_DTA.R
# Builds portfolio/wls_subset.csv from the restricted Wisconsin Longitudinal
# Study (WLS) file. The raw file requires permission from the WLS and is not
# included in this project.
#
# To run: place wls_main_public_2026_v1.dta in the project root (the folder
# that contains portfolio/), then run this script from that folder.

library(haven)
library(tidyverse)

# Read the raw WLS file (19,046 respondents, 12,864 columns)
my_data <- read_dta("wls_main_public_2026_v1.dta")

# Keep the variables used in the case study and give them readable names
my_subset <- my_data |>
  select(
    height = r06_z_x010rec_q,
    looks  = r06_z_a103rea_i,
    iq     = ad_g_gwiiq_j,
    income = r06_z_pu50rec_i,
    sex    = sd_z_sexrsp,
    bmi    = ad_g_srbmi,
    waist  = r06_z_x457re_i,
    respid = respidpub
  ) |>
  filter(
    height >= 0,
    looks  >= 0,
    iq     >= 0,
    income > 15080,  # 2011 federal minimum wage ($7.25) x 40 hours x 52 weeks
    waist  > 0,
    bmi    > -4
  ) |>
  na.omit()

# WLS codes sex as 1 = male, 2 = female; recode to 0 = male, 1 = female
my_subset$sex <- my_subset$sex - 1

# Check that every row is a different person
stopifnot(n_distinct(my_subset$respid) == nrow(my_subset))
message("Cleaned subset: N = ", nrow(my_subset))

# Write the analysis file without the respondent ID, which the case study does not use
dir.create("portfolio", showWarnings = FALSE)
my_subset |>
  select(-respid) |>
  write_csv("portfolio/wls_subset.csv")