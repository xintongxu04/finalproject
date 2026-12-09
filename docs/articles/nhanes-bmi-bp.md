# BMI and systolic blood pressure

## Abstract

Earlier NHANES research linked BMI to hypertension and found differences
by age ([Chirinos et al. 2009](#ref-Chirinos2009)). I examine whether
BMI is associated with systolic blood pressure among adults aged 40 and
older using the 2009–2012 `NHANESraw` educational extract. In 6392
complete cases, survey-weighted linear regression estimated **0.74 mmHg
higher systolic pressure per 5 kg/m² higher BMI** (95% CI: 0.37 to
1.10), adjusting for age, sex, race/ethnicity, education,
income-to-poverty ratio, and survey cycle. Income sensitivity analyses
also gave positive estimates. The findings suggest a small positive
association, but the cross-sectional design, complete-case selection,
and educational data extract limit interpretation. They do not establish
a causal effect of BMI on blood pressure.

## Data and provenance

The original provider is the CDC’s National Center for Health
Statistics. The two cycles are **2009–2010 and 2011–2012** ([National
Center for Health Statistics 2011](#ref-NHANES2009),
[2015](#ref-NHANES2011)). I use `NHANESraw` from the `NHANES` R package,
version 2.1.4 ([Pruim 2026](#ref-NHANESpackage)), accessed locally on
December 8, 2026. Each of its 20293 rows represents one participant;
participant IDs are unique. This is the raw educational extract, not the
10,000-row resampled `NHANES` object.

The package documentation warns that this extract is adapted for
teaching and is not a research database. A research study should use the
original CDC files and verify all derivations. Dataset and variable
documentation is available in the [NHANES package
manual](https://cran.r-project.org/web/packages/NHANES/NHANES.pdf). No
external data are downloaded when this article is rendered.

| Variable | Role and coding |
|:---|:---|
| `BMI` | Exposure, kg/m²; divided by 5 in regression |
| `BPSysAve` | Outcome, combined systolic blood pressure reading, mmHg |
| `Age` | Continuous years; ages 80+ are recorded as 80 |
| `Sex`, `Race1`, `Education` | Categorical covariates; retain the extract’s categories |
| `Poverty` | Family income-to-poverty ratio, capped at 5 |
| `SurveyYr` | Categorical survey cycle |
| `WTMEC2YR`, `SDMVSTRA`, `SDMVPSU` | Examination weights, strata, and primary sampling units |

`Race1` provides categories available in both cycles; `Race3` is not
available in 2009–2010. Race/ethnicity is used as a demographic
adjustment variable, not as a biological explanation. BMI, blood
pressure, age, and income remain on their recorded scales; extreme
observations are not removed simply for being large.

## Selection and missing values

Code

``` r
flow <- data.frame(
  Step = c("All participants", "Age 40 or older", "Also positive examination weight and design data",
           "Also observed BMI and systolic pressure", "Also complete adjustment variables"),
  N = c(nrow(x), sum(x$adult), sum(x$adult & x$valid_design),
        sum(x$adult & x$valid_design & complete.cases(x[c("BMI", "BPSysAve")])) , nrow(d)))
flow$Excluded_at_step <- c(NA, -diff(flow$N))
knitr::kable(flow, caption = "Sequential sample selection; counts are unweighted.")
```

| Step                                             |     N | Excluded_at_step |
|:-------------------------------------------------|------:|-----------------:|
| All participants                                 | 20293 |               NA |
| Age 40 or older                                  |  7738 |            12555 |
| Also positive examination weight and design data |  7467 |              271 |
| Also observed BMI and systolic pressure          |  7060 |              407 |
| Also complete adjustment variables               |  6392 |              668 |

Sequential sample selection; counts are unweighted.

Code

``` r
missing_summary(x[x$adult, ], c("BMI", "BPSysAve", "Age", "Sex", "Race1", "Education", "Poverty", "SurveyYr")) |>
  knitr::kable(caption = "Missingness among all participants aged 40 or older.")
```

| variable  | observed | missing | percent_missing |
|:----------|---------:|--------:|----------------:|
| BMI       |     7347 |     391 |             5.1 |
| BPSysAve  |     7157 |     581 |             7.5 |
| Age       |     7738 |       0 |             0.0 |
| Sex       |     7738 |       0 |             0.0 |
| Race1     |     7738 |       0 |             0.0 |
| Education |     7721 |      17 |             0.2 |
| Poverty   |     6948 |     790 |            10.2 |
| SurveyYr  |     7738 |       0 |             0.0 |

Missingness among all participants aged 40 or older.

The main analysis uses complete cases without imputation. The survey
design is created from all participants with positive examination
weights before subsetting adults and complete cases. Thus, people
outside the analysis domain remain represented in the design’s variance
calculations. Examination weights are divided by two when pooling the
two cycles, following CDC guidance ([National Center for Health
Statistics, n.d.](#ref-NHANESweights)). Weights account for the survey
design and examination nonresponse, but do not automatically correct
missing individual variables.

## Descriptive statistics

Code

``` r
vars <- c("Age", "BMI", "BPSysAve", "Poverty")
means <- svymean(~Age + BMI + BPSysAve + Poverty, primary)
sds <- sqrt(diag(as.matrix(svyvar(~Age + BMI + BPSysAve + Poverty, primary))))
tab <- data.frame(Variable = vars, N = nrow(d),
                  Weighted_mean = as.numeric(coef(means)), Weighted_SD = sds,
                  Minimum = vapply(d[vars], min, numeric(1)), Maximum = vapply(d[vars], max, numeric(1)))
knitr::kable(tab, digits = 2, row.names = FALSE,
             caption = "Continuous variables in the complete-case sample. SD describes variation, not uncertainty in the mean.")
```

| Variable |    N | Weighted_mean | Weighted_SD | Minimum | Maximum |
|:---------|-----:|--------------:|------------:|--------:|--------:|
| Age      | 6392 |         57.37 |       11.66 |   40.00 |   80.00 |
| BMI      | 6392 |         29.18 |        6.54 |   13.18 |   84.87 |
| BPSysAve | 6392 |        124.72 |       18.04 |   78.00 |  233.00 |
| Poverty  | 6392 |          3.16 |        1.63 |    0.00 |    5.00 |

Continuous variables in the complete-case sample. SD describes
variation, not uncertainty in the mean.

Code

``` r
categorical <- do.call(rbind, lapply(c("Sex", "Race1", "Education", "SurveyYr"), function(v) {
  counts <- table(d[[v]])
  wt <- svytable(reformulate(v), primary)
  data.frame(Variable = v, Category = names(counts), N = as.integer(counts),
             Weighted_percent = 100 * as.numeric(wt[names(counts)]) / sum(wt))
}))
knitr::kable(categorical, digits = 1, row.names = FALSE,
             caption = "Unweighted counts and survey-weighted percentages.")
```

| Variable  | Category       |    N | Weighted_percent |
|:----------|:---------------|-----:|-----------------:|
| Sex       | female         | 3233 |             52.3 |
| Sex       | male           | 3159 |             47.7 |
| Race1     | Black          | 1423 |             10.1 |
| Race1     | Hispanic       |  609 |              4.3 |
| Race1     | Mexican        |  829 |              5.7 |
| Race1     | White          | 2957 |             73.9 |
| Race1     | Other          |  574 |              5.9 |
| Education | 8th Grade      |  822 |              6.5 |
| Education | 9 - 11th Grade |  998 |             11.8 |
| Education | High School    | 1422 |             22.3 |
| Education | Some College   | 1703 |             28.9 |
| Education | College Grad   | 1447 |             30.5 |
| SurveyYr  | 2009_10        | 3437 |             48.8 |
| SurveyYr  | 2011_12        | 2955 |             51.2 |

Unweighted counts and survey-weighted percentages.

Code

``` r
ggplot(d, aes(BMI, BPSysAve)) +
  geom_point(alpha = 0.12, size = 0.8, color = "#23628a") +
  labs(x = "BMI (kg/m²)", y = "Systolic blood pressure (mmHg)")
```

![](nhanes-bmi-bp_files/figure-html/fig-bmi-sbp-1.png)

Figure 1: Observed BMI and systolic blood pressure among complete cases.
Points are unweighted observations; this plot is descriptive, not an
adjusted regression estimate.

## Adjusted analysis

I fit survey-weighted linear regression with
[`survey::svyglm()`](https://rdrr.io/pkg/survey/man/svyglm.html)
([Lumley 2024](#ref-surveyPackage)). The model includes BMI per 5 units,
linear age and poverty ratio, and categorical sex, race/ethnicity,
education, and cycle. These adjustments follow the proposal. The
confidence interval uses the design-based standard error and a t
reference distribution with the model’s 20 residual degrees of freedom.

Code

``` r
fit <- svyglm(BPSysAve ~ BMI5 + Age + Sex + Race1 + Education + Poverty + SurveyYr,
              design = primary)
knitr::kable(data.frame(
  Contrast = "5 kg/m² higher BMI", N = nrow(d),
  Difference_mmHg = coef(fit)["BMI5"],
  Lower_95CI = confint(fit, "BMI5")[1], Upper_95CI = confint(fit, "BMI5")[2]),
  digits = 3, row.names = FALSE)
```

| Contrast           |    N | Difference_mmHg | Lower_95CI | Upper_95CI |
|:-------------------|-----:|----------------:|-----------:|-----------:|
| 5 kg/m² higher BMI | 6392 |           0.736 |      0.373 |        1.1 |

The interval excludes zero, but the estimated difference is small
compared with the variation in individual blood pressure. Medication
use, diet, and other unmeasured factors could affect the association.

## Sensitivity analyses and diagnostics

To assess missing income, I first omit poverty from the model in the
same complete cases, then fit that model in the larger sample that has
all other variables. This separates a change in adjustment from a change
in sample.

Code

``` r
no_income <- svyglm(BPSysAve ~ BMI5 + Age + Sex + Race1 + Education + SurveyYr, design = primary)
expanded <- subset(design, adult & complete_no_income)
expanded_fit <- svyglm(BPSysAve ~ BMI5 + Age + Sex + Race1 + Education + SurveyYr, design = expanded)
fits <- list("Primary, with income" = fit, "Same sample, without income" = no_income,
             "Expanded sample, without income" = expanded_fit)
sens <- do.call(rbind, lapply(names(fits), function(nm) {
  m <- fits[[nm]]; limits <- confint(m, "BMI5")
  data.frame(Model = nm, N = nobs(m), Difference = coef(m)["BMI5"],
             Lower_95CI = limits[1], Upper_95CI = limits[2])
}))
knitr::kable(sens, digits = 3, row.names = FALSE)
```

| Model                           |    N | Difference | Lower_95CI | Upper_95CI |
|:--------------------------------|-----:|-----------:|-----------:|-----------:|
| Primary, with income            | 6392 |      0.736 |      0.373 |      1.100 |
| Same sample, without income     | 6392 |      0.752 |      0.384 |      1.119 |
| Expanded sample, without income | 7048 |      0.934 |      0.497 |      1.371 |

The estimates remain positive, but the expanded sample gives a somewhat
larger estimate. This does not remove selection bias or replace an
analysis of the missing-data mechanism.

As an additional diagnostic, I add a quadratic BMI term. This was not
the primary model specified in the proposal.

Code

``` r
quadratic <- svyglm(BPSysAve ~ BMI5 + I(BMI5^2) + Age + Sex + Race1 + Education + Poverty + SurveyYr,
                    design = primary)
shape_test <- regTermTest(quadratic, ~I(BMI5^2))
shape_test
```

    Wald test for I(BMI5^2)
     in svyglm(formula = BPSysAve ~ BMI5 + I(BMI5^2) + Age + Sex + Race1 +
        Education + Poverty + SurveyYr, design = primary)
    F =  0.00691054  on  1  and  19  df: p= 0.93462 

The quadratic term’s Wald-test p-value is 0.935, giving little evidence
for this particular departure from linearity. It does not establish that
the entire model is correctly specified.

Code

``` r
ggplot(data.frame(fitted = fitted(fit), residual = residuals(fit, type = "response")),
       aes(fitted, residual)) + geom_point(alpha = 0.15, size = 0.8) +
  geom_hline(yintercept = 0, color = "#b34035") +
  labs(x = "Fitted systolic pressure (mmHg)", y = "Residual (mmHg)")
```

![](nhanes-bmi-bp_files/figure-html/fig-nhanes-residuals-1.png)

Figure 2: Residuals against fitted systolic pressure. The red line marks
zero.

## Limitations and conclusion

The analysis is cross-sectional and cannot establish temporal order or a
causal effect. Complete-case selection may change the represented
population; weights do not solve item missingness. Age and poverty are
top-coded, age is modeled linearly, and the educational extract does not
include all relevant confounders or treatment information. The findings
describe these historical cycles and should not be presented as current
population estimates.

Within these limits, higher BMI was associated with slightly higher
systolic pressure. The direction was consistent in the income
sensitivity analyses.

## Reproducibility

The preparation and missingness functions are documented on the
package’s Reference page. Code is available in the expandable blocks
above. The submitted
[proposal](https://xintongxu04.github.io/finalproject/articles/proposal.md)
is unchanged.

Code

``` r
sessionInfo()
```

    R version 4.5.1 (2025-06-13)
    Platform: aarch64-apple-darwin20
    Running under: macOS Tahoe 26.7.4

    Matrix products: default
    BLAS:   /Library/Frameworks/R.framework/Versions/4.5-arm64/Resources/lib/libRblas.0.dylib
    LAPACK: /Library/Frameworks/R.framework/Versions/4.5-arm64/Resources/lib/libRlapack.dylib;  LAPACK version 3.12.1

    locale:
    [1] C.UTF-8/C.UTF-8/C.UTF-8/C/C.UTF-8/C.UTF-8

    time zone: America/New_York
    tzcode source: internal

    attached base packages:
    [1] grid      stats     graphics  grDevices utils     datasets  methods
    [8] base

    other attached packages:
    [1] ggplot2_4.0.4      survey_4.5         survival_3.8-12    Matrix_1.7-6
    [5] finalproject_0.0.6

    loaded via a namespace (and not attached):
     [1] gtable_0.3.6       jsonlite_2.0.0     dplyr_1.2.1        compiler_4.5.1
     [5] tidyselect_1.2.1   Rcpp_1.1.2         splines_4.5.1      scales_1.4.0
     [9] yaml_2.3.12        fastmap_1.2.0      lattice_0.23-1     R6_2.6.1
    [13] labeling_0.4.3     generics_0.1.4     knitr_1.52         tibble_3.3.1
    [17] DBI_1.3.0          pillar_1.11.1      RColorBrewer_1.1-3 rlang_1.3.0
    [21] xfun_0.62          S7_0.2.2           otel_0.3.0         cli_3.6.6
    [25] withr_3.0.3        magrittr_2.0.5     digest_0.6.39      lifecycle_1.0.5
    [29] vctrs_0.7.3        evaluate_1.0.5     glue_1.8.1         farver_2.1.2
    [33] mitools_2.7        rmarkdown_2.32     tools_4.5.1        pkgconfig_2.0.3
    [37] htmltools_0.5.9   

## References

Chirinos, Julio A., Stanley S. Franklin, Raymond R. Townsend, and
Leopoldo Raij. 2009. “Body Mass Index and Hypertension Hemodynamic
Subtypes in the Adult US Population.” *Archives of Internal Medicine*
169 (6): 580–86. <https://doi.org/10.1001/archinternmed.2008.611>.

Lumley, Thomas. 2024. *Survey: Analysis of Complex Survey Samples*.
<https://CRAN.R-project.org/package=survey>.

National Center for Health Statistics. 2011. *NHANES 2009–2010:
Demographic Variables and Sample Weights (DEMO_f)*.
<https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2009/DataFiles/DEMO_F.htm>.

National Center for Health Statistics. 2015. *NHANES 2011–2012:
Demographic Variables and Sample Weights (DEMO_g)*.
<https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2011/DataFiles/DEMO_G.htm>.

National Center for Health Statistics. n.d. *NHANES Tutorials:
Weighting*. <https://wwwn.cdc.gov/nchs/nhanes/tutorials/weighting.aspx>.

Pruim, Randall. 2026. *NHANES: Data from the US National Health and
Nutrition Examination Study*.
<https://doi.org/10.32614/CRAN.package.NHANES>.
