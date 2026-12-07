# finalproject

This BST260 final project studies BMI and blood pressure, and
differences in the size of reported foodborne outbreaks. The two
analyses use separate public health datasets.

## Objectives

- **BMI and blood pressure:** Use `NHANESraw` (2009–2012) to examine the
  association between BMI and average systolic blood pressure among
  adults aged 40 and older. Survey-weighted linear regression will
  estimate the adjusted difference in blood pressure per 5-unit increase
  in BMI.
- **Foodborne outbreak setting and size:** Use the foodborne records in
  the bundled CDC `waterborne` dataset (2009–2023) to compare reported
  illness counts between restaurant and private-home food-preparation
  settings. Quasi-Poisson regression will adjust for year, season, and
  state.

## Outcomes and current status

The proposal and analysis plan are complete. The analyses are still in
progress; no statistical findings are reported yet. Each analysis will
have a vignette with data sources, cleaning steps, descriptive
statistics, plots, estimates with 95% confidence intervals, and
limitations. The main outcomes are systolic blood pressure in mmHg and
the number of illnesses per reported outbreak.

These observational analyses will describe associations. The NHANES data
are cross-sectional, and the outbreak data do not include the number of
people exposed, so outbreak size cannot establish individual illness
risk.

## Project materials

- [Project website](https://xintongxu04.github.io/finalproject/)
- [Project
  proposal](https://xintongxu04.github.io/finalproject/articles/proposal.html)
- [CDC outbreak data
  documentation](https://xintongxu04.github.io/finalproject/reference/waterborne.html)

## Installation

``` r
devtools::install_github("xintongxu04/finalproject")
data("waterborne", package = "finalproject")
```

The NHANES analysis will use `NHANESraw` from the `NHANES` R package.
