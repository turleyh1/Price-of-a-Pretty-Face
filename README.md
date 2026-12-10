# The Price of a Pretty Face

This STAT 330 project examines the relationship between perceived attractiveness and annual income among 1957 Wisconsin high school graduates. Its central question is whether perceived attractiveness is associated with annual income after accounting for height, cognitive ability (IQ), sex, BMI, and waist circumference.

## Repository contents

- `Clean_DTA.R` — data-cleaning script that extracts the seven analysis variables from the raw Wisconsin Longitudinal Study (WLS) dataset, filters invalid/missing codes and incomes at or below $15,080, recodes sex (`0` = male, `1` = female), and writes `portfolio/wls_subset.csv` ($N = 2{,}736$).
- `portfolio/index.qmd` — Quarto source for the final case study, including exploratory data analysis, baseline and log-transformed OLS models, interaction specifications, and machine-learning comparisons.
- `portfolio/ai-use.qmd` — Quarto source documenting substantive AI prompts, group decisions, independent verification checks, and limitations.
- `portfolio/_quarto.yml` & `portfolio/styles.css` — website configuration and styling files.
- `portfolio/docs/` — rendered HTML website deployed to GitHub Pages.

## Data and privacy

The analysis uses restricted-access data from the Wisconsin Longitudinal Study (WLS; Herd, Carr, & Roan, 2014). Because the raw WLS data (`wls_main_public_2026_v1.dta`) requires formal approval from the WLS and cannot be redistributed publicly, neither the raw `.dta` file nor the processed `portfolio/wls_subset.csv` file is included in this repository or submission archive.

To obtain the dataset and review data-access terms, visit the [Wisconsin Longitudinal Study data portal](https://researchers.wls.wisc.edu/front-page/data/). Protect participant confidentiality, do not attempt to identify participants, and do not upload participant-level WLS data to external AI services.

## Requirements

- [Quarto](https://quarto.org/docs/get-started/)
- R
- R packages: `tidyverse`, `haven`, `ranger`, `mgcv`, `xgboost`, and `knitr`

## Reproducing the analysis and rendering the website

1. Request access and download `wls_main_public_2026_v1.dta` from the WLS portal, then place it in the repository root directory.
2. Run `Clean_DTA.R` from the repository root to generate `portfolio/wls_subset.csv`:

```sh
Rscript Clean_DTA.R
```

3. Render or preview the Quarto website inside `portfolio/`:

```sh
cd portfolio
quarto render
```

The live website is published at [https://turleyh1.github.io/Price-of-a-Pretty-Face/](https://turleyh1.github.io/Price-of-a-Pretty-Face/).

## Authors

Bradley Swalberg, Heidi Turley, and Henri Ly.
