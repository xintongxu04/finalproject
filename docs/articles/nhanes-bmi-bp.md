# BMI and systolic blood pressure

## Abstract

I used NHANES data from 2009–2012 to study whether higher BMI was
associated with higher systolic blood pressure among adults aged 40 and
older. Among 6392 participants with complete data, a 5-unit higher BMI
was associated with 0.74 mmHg higher blood pressure (95% CI: 0.37 to
1.10) after adjustment. The association was small and positive.

## Data

An earlier NHANES study found an association between BMI and
hypertension ([Chirinos et al. 2009](#ref-Chirinos2009)). I examined a
related question using systolic blood pressure as a continuous outcome.

I used `NHANESraw` from the `NHANES` R package, version 2.1.4, accessed
December 8, 2026 ([Pruim 2026](#ref-NHANESpackage)). It contains 20293
participants from the CDC’s 2009–2010 and 2011–2012 cycles, with one row
per person ([National Center for Health Statistics
2011](#ref-NHANES2009), [2015](#ref-NHANES2011)). The data are provided
as a teaching extract. Variable details are in the [package
manual](https://cran.r-project.org/web/packages/NHANES/NHANES.pdf).

| Variable | Use in this analysis |
|:---|:---|
| `BMI` | BMI in kg/m²; divided by 5 in the model |
| `BPSysAve` | Systolic blood pressure in mmHg |
| `Age` | Age in years, capped at 80 |
| `Sex`, `Race1`, `Education` | Categorical adjustment variables |
| `Poverty` | Family income-to-poverty ratio, capped at 5 |
| `SurveyYr` | Survey cycle |
| `WTMEC2YR`, `SDMVSTRA`, `SDMVPSU` | Examination weights, strata, and sampling units |

I used `Race1` to adjust for race/ethnicity because it is available in
both cycles.

## Selecting participants

I kept adults aged 40 or older with valid survey information and
complete model variables. The tables show the exclusions and missing
values.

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

I used complete cases. I created the survey design before selecting the
adult subgroup. To combine the cycles, I divided the two-year
examination weights by two ([National Center for Health Statistics,
n.d.](#ref-NHANESweights)). These weights account for the sampling
design.

## Descriptive statistics

Means, standard deviations, and percentages below use survey weights.
Counts and ranges are unweighted.

Code

``` r
vars <- c("Age", "BMI", "BPSysAve", "Poverty")
means <- svymean(~Age + BMI + BPSysAve + Poverty, primary)
sds <- sqrt(diag(as.matrix(svyvar(~Age + BMI + BPSysAve + Poverty, primary))))
tab <- data.frame(Variable = vars, N = nrow(d),
                  Weighted_mean = as.numeric(coef(means)), Weighted_SD = sds,
                  Minimum = vapply(d[vars], min, numeric(1)), Maximum = vapply(d[vars], max, numeric(1)))
knitr::kable(tab, digits = 2, row.names = FALSE,
             caption = "Continuous variables in the complete-case sample.")
```

| Variable |    N | Weighted_mean | Weighted_SD | Minimum | Maximum |
|:---------|-----:|--------------:|------------:|--------:|--------:|
| Age      | 6392 |         57.37 |       11.66 |   40.00 |   80.00 |
| BMI      | 6392 |         29.18 |        6.54 |   13.18 |   84.87 |
| BPSysAve | 6392 |        124.72 |       18.04 |   78.00 |  233.00 |
| Poverty  | 6392 |          3.16 |        1.63 |    0.00 |    5.00 |

Continuous variables in the complete-case sample.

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

Figure 1: BMI and systolic blood pressure among complete cases. Each
point represents one participant.

## BMI and blood pressure

I used survey-weighted linear regression, adjusting for age, sex,
race/ethnicity, education, income-to-poverty ratio, and cycle ([Lumley
2024](#ref-surveyPackage)). BMI, age, and income were continuous.
Confidence intervals use survey-based standard errors and a t
distribution with 20 residual degrees of freedom.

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

A 5-unit higher BMI was associated with 0.74 mmHg higher systolic blood
pressure. The confidence interval excludes zero. The estimated
difference is small.

## Checking the result

I removed income from the model, first using the same participants and
then adding those with missing income but complete data on the other
variables.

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

The estimates stayed positive. Including participants with missing
income gave a larger estimate. I also added a squared BMI term to check
for a curved relationship.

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

The squared term was not statistically significant (p = 0.935), so I
kept the linear model. The residual plot is shown below.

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

## Discussion

Higher BMI was associated with slightly higher systolic blood pressure.
The association remained positive when I changed how income was handled.

These results describe a cross-sectional association. The main
limitations are complete-case selection and limited adjustment for
factors such as medication use and diet. Age and income were capped and
modeled linearly in this historical teaching dataset.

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
