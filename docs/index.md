# finalproject

This BST260 final project studies BMI and blood pressure, and
differences in the size of reported foodborne outbreaks. The two
analyses use separate public health datasets.

## Objectives

- **BMI and blood pressure:** Use `NHANESraw` (2009–2012) to examine the
  association between BMI and average systolic blood pressure among
  adults aged 40 and older. Survey-weighted linear regression estimates
  the adjusted difference in blood pressure per 5-unit increase in BMI.
- **Foodborne outbreak setting and size:** Use the foodborne records in
  the bundled CDC `waterborne` dataset (2009–2023) to compare reported
  illness counts between restaurant and private-home food-preparation
  settings. Quasi-Poisson regression adjusts for year, season, and
  state.

## Findings

- **BMI and blood pressure:** Among 6,392 complete cases, a 5 kg/m²
  higher BMI was associated with 0.74 mmHg higher systolic pressure (95%
  CI: 0.37 to 1.10) after adjustment. Income sensitivity analyses gave
  similar positive associations.
- **Foodborne outbreaks:** Among 6,763 outbreaks, the adjusted
  restaurant/home mean illness count ratio was 1.04 (95% CI: 0.90 to
  1.20). There was no clear difference in the primary analysis. Results
  were sensitive to excluding the largest outbreaks, and etiology
  missingness differed by setting.

These are observational associations. The NHANES package provides an
educational extract of historical cross-sectional data, and
complete-case selection may introduce bias. Outbreak reporting is
incomplete, and the data do not include the number of people exposed, so
outbreak size cannot establish individual illness risk. Each analysis
vignette includes provenance, methods, descriptive statistics,
diagnostics, sensitivity analyses, and limitations.

## Project materials

- [Project website](https://xintongxu04.github.io/finalproject/)
- [Project
  proposal](https://xintongxu04.github.io/finalproject/articles/proposal.html)
- [BMI and blood pressure
  analysis](https://xintongxu04.github.io/finalproject/articles/nhanes-bmi-bp.html)
- [Foodborne outbreak
  analysis](https://xintongxu04.github.io/finalproject/articles/foodborne-outbreaks.html)
- [CDC outbreak data
  documentation](https://xintongxu04.github.io/finalproject/reference/waterborne.html)

## Installation

``` r
devtools::install_github("xintongxu04/finalproject", dependencies = TRUE)
data("waterborne", package = "finalproject")
```

The NHANES analysis uses `NHANESraw` from the `NHANES` R package. To
rebuild the website from a local checkout with Quarto installed, run:

``` r
pkgdown::build_site()
```
