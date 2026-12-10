# finalproject

For my BST260 final project, I used two datasets from class to study BMI
and blood pressure, and the size of reported foodborne outbreaks.

## Objectives

- **BMI and blood pressure:** Among adults aged 40 and older, is higher
  BMI associated with higher systolic blood pressure? I used `NHANESraw`
  (2009–2012) and survey-weighted linear regression.
- **Foodborne outbreaks:** Do reported outbreak sizes differ between
  restaurants and private homes? I used foodborne records from the CDC
  `waterborne` dataset (2009–2023) and quasi-Poisson regression.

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

The NHANES analysis shows an association, not a causal effect. It uses
older data adapted for teaching and excludes participants with missing
values. The outbreak data rely on incomplete reporting and do not
include the number of people exposed, so they cannot tell us which
setting is safer. The two reports below explain the data, methods,
results, and limitations.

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
