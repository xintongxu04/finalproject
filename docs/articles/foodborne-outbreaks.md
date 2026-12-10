# Foodborne outbreak setting and size

## Abstract

I compared restaurant and private-home foodborne outbreaks using 6763
reported outbreaks from 2009–2023. After adjusting for year, season, and
state, the restaurant/home mean illness count ratio was 1.04 (95% CI:
0.90 to 1.20). There was no clear difference in the main analysis, but
excluding the largest outbreaks changed the result. Outbreak size alone
cannot tell us whether eating at a restaurant is safer than eating at
home.

## Data

A CDC report found differences in outbreak size across food-preparation
settings ([Dewey-Mattia et al. 2018](#ref-DeweyMattia2018)). I examined
this comparison over a longer period, focusing on restaurants and homes.

I used the course template’s `waterborne` dataset, accessed December 8,
2026. Despite its name, it includes several transmission modes. Its
66713 records come from the CDC National Outbreak Reporting System
(NORS), which receives voluntary reports from health departments
([Centers for Disease Control and Prevention 2025](#ref-NORSdata),
[n.d.](#ref-NORSdataset)). Each record represents one outbreak. For
foodborne outbreaks, setting means **where food was prepared**, not
necessarily where it was eaten.

Source file details

The [CDC
dataset](https://data.cdc.gov/Foodborne-Waterborne-and-Related-Diseases/NORS/5xkq-dg7x/about_data)
is `5xkq-dg7x`, with documented endpoint
`https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json`. The bundled
`waterborne.rda` entered the template in commit `8c4dc6a` on November
10, 2026. Its original download date was not recorded. Its MD5 is
`7e8efb51490a532ebe9982fe48d0f970`. This version ends in 2023; rendering
does not download updated records. IDs are checked for duplicates, and
year, month, and illness counts are converted from text to numbers.

## Selecting outbreaks

I selected foodborne outbreaks from 2009–2023 in a single US state or
DC. Records needed a restaurant or private-home setting, a valid month,
and at least two illnesses, following CDC’s outbreak definition. Other,
unknown, and mixed settings, multistate outbreaks, and territories were
excluded.

Setting and season coding

- Restaurant: every setting label starts with `Restaurant:`.
- Private home: every label is `Private home/residence`,
  `Residence - Single-family home`, or `Residence - Multi-unit housing`.
- Multiple labels are retained only if they belong to the same group.

Private home is the reference. Year and state are categorical. Winter is
December–February, spring March–May, summer June–August, and fall
September–November.

Code

``` r
stage1 <- !is.na(x$primary_mode) & x$primary_mode == "Food"
stage2 <- x$food_period
stage3 <- stage2 & x$single_state
stage4 <- stage3 & !is.na(x$setting_group)
flow <- data.frame(
  Step = c("All modes in snapshot", "Foodborne", "2009-2023", "Single US state or DC",
           "Restaurant or private home only", "Valid count and month"),
  N = c(nrow(x), sum(stage1), sum(stage2), sum(stage3), sum(stage4), nrow(d)))
flow$Excluded_at_step <- c(NA, -diff(flow$N))
knitr::kable(flow, caption = "Sequential outbreak selection.")
```

| Step                            |     N | Excluded_at_step |
|:--------------------------------|------:|-----------------:|
| All modes in snapshot           | 66713 |               NA |
| Foodborne                       | 24729 |            41984 |
| 2009-2023                       | 11358 |            13371 |
| Single US state or DC           | 10614 |              744 |
| Restaurant or private home only |  6763 |             3851 |
| Valid count and month           |  6763 |                0 |

Sequential outbreak selection.

Code

``` r
missing_summary(x[stage2, ], c("state", "setting", "illnesses", "month", "etiology_group")) |>
  knitr::kable(caption = "Missingness in foodborne records from 2009-2023. Unclassified etiologies also count as missing in etiology_group.")
```

| variable       | observed | missing | percent_missing |
|:---------------|---------:|--------:|----------------:|
| state          |    11358 |       0 |             0.0 |
| setting        |    10577 |     781 |             6.9 |
| illnesses      |    11358 |       0 |             0.0 |
| month          |    11358 |       0 |             0.0 |
| etiology_group |     8639 |    2719 |            23.9 |

Missingness in foodborne records from 2009-2023. Unclassified etiologies
also count as missing in etiology_group.

All 6763 records in the two setting groups had valid illness counts and
months. I kept records with missing etiology (the reported cause of the
outbreak) in the main analysis.

## Descriptive statistics

Code

``` r
descriptive <- do.call(rbind, lapply(levels(d$setting_group), function(g) {
  z <- d[d$setting_group == g, ]
  data.frame(Setting = g, Outbreaks = nrow(z), Total_illnesses = sum(z$illnesses),
             Mean = mean(z$illnesses), Median = median(z$illnesses),
             Q1 = unname(quantile(z$illnesses, .25)), Q3 = unname(quantile(z$illnesses, .75)),
             Maximum = max(z$illnesses))
}))
knitr::kable(descriptive, digits = 2, row.names = FALSE)
```

| Setting      | Outbreaks | Total_illnesses |  Mean | Median |  Q1 |  Q3 | Maximum |
|:-------------|----------:|----------------:|------:|-------:|----:|----:|--------:|
| Private home |       927 |           10187 | 10.99 |      6 |   3 |  13 |     350 |
| Restaurant   |      5836 |           62812 | 10.76 |      5 |   3 |  10 |     690 |

Means exceeded medians in both settings because some outbreaks were much
larger than others. The boxplot uses a log scale to show the
distributions.

Code

``` r
ggplot(d, aes(setting_group, illnesses, fill = setting_group)) +
  geom_boxplot(outlier.alpha = 0.25, width = .5) + scale_y_log10() +
  scale_fill_manual(values = c("#7a9c7c", "#417da4")) +
  labs(x = "Preparation setting", y = "Illnesses per outbreak (log scale)") +
  guides(fill = "none")
```

![](foodborne-outbreaks_files/figure-html/fig-outbreak-size-1.png)

Figure 1: Reported illnesses per outbreak by preparation setting, on a
logarithmic scale. Boxes show the median and interquartile range; dots
show observations beyond the whiskers.

Code

``` r
knitr::kable(as.data.frame.matrix(table(d$year, d$setting_group)),
             caption = "Number of included outbreaks by year and setting.")
```

|      | Private home | Restaurant |
|:-----|-------------:|-----------:|
| 2009 |           58 |        293 |
| 2010 |           62 |        363 |
| 2011 |           79 |        336 |
| 2012 |           72 |        426 |
| 2013 |           71 |        429 |
| 2014 |           74 |        472 |
| 2015 |           70 |        474 |
| 2016 |           72 |        467 |
| 2017 |           66 |        495 |
| 2018 |           92 |        612 |
| 2019 |           68 |        514 |
| 2020 |           31 |        157 |
| 2021 |           39 |        251 |
| 2022 |           33 |        279 |
| 2023 |           40 |        268 |

Number of included outbreaks by year and setting.

Code

``` r
knitr::kable(as.data.frame.matrix(table(d$season, d$setting_group)),
             caption = "Number of included outbreaks by season and setting.")
```

|        | Private home | Restaurant |
|:-------|-------------:|-----------:|
| Winter |          168 |       1640 |
| Spring |          220 |       1698 |
| Summer |          306 |       1376 |
| Fall   |          233 |       1122 |

Number of included outbreaks by season and setting.

The sample covers 51 states/DC. These counts reflect reported outbreaks,
rather than all outbreaks that occurred.

Counts by state and setting

Code

``` r
knitr::kable(as.data.frame.matrix(table(d$state, d$setting_group)))
```

|                      | Private home | Restaurant |
|:---------------------|-------------:|-----------:|
| Alabama              |            4 |         25 |
| Alaska               |           25 |         14 |
| Arizona              |           13 |         94 |
| Arkansas             |            7 |         11 |
| California           |           45 |        767 |
| Colorado             |           29 |        257 |
| Connecticut          |           12 |        114 |
| Delaware             |            0 |          8 |
| District of Columbia |            1 |          7 |
| Florida              |          116 |        421 |
| Georgia              |           19 |        130 |
| Hawaii               |           26 |         39 |
| Idaho                |           14 |         21 |
| Illinois             |           22 |        373 |
| Indiana              |            4 |         23 |
| Iowa                 |           11 |         51 |
| Kansas               |           13 |        197 |
| Kentucky             |            4 |         26 |
| Louisiana            |            3 |         13 |
| Maine                |            3 |         12 |
| Maryland             |           30 |        150 |
| Massachusetts        |           13 |         84 |
| Michigan             |           18 |        239 |
| Minnesota            |           53 |        395 |
| Mississippi          |            1 |          7 |
| Missouri             |           10 |         21 |
| Montana              |            3 |         13 |
| Nebraska             |            8 |         16 |
| Nevada               |            5 |         21 |
| New Hampshire        |            3 |         19 |
| New Jersey           |           13 |         36 |
| New Mexico           |            7 |         11 |
| New York             |           42 |        342 |
| North Carolina       |            5 |         27 |
| North Dakota         |            4 |         17 |
| Ohio                 |           83 |        477 |
| Oklahoma             |            3 |         11 |
| Oregon               |           33 |        112 |
| Pennsylvania         |           20 |         81 |
| Rhode Island         |            4 |         65 |
| South Carolina       |           14 |         88 |
| South Dakota         |            2 |          1 |
| Tennessee            |           12 |        132 |
| Texas                |           37 |        164 |
| Utah                 |           18 |         93 |
| Vermont              |            2 |          8 |
| Virginia             |           17 |        118 |
| Washington           |           29 |        342 |
| West Virginia        |            4 |         10 |
| Wisconsin            |           58 |        125 |
| Wyoming              |            5 |          8 |

## Comparing outbreak sizes

I used quasi-Poisson regression to allow for the large variation in
illness counts, adjusting for year, season, and state. The exponentiated
restaurant coefficient compares mean counts, not individual illness
risk. There is no offset because the number of people exposed is
unavailable. Confidence intervals use the estimated dispersion and a t
distribution.

Code

``` r
fit <- glm(illnesses ~ setting_group + factor(year) + season + factor(state),
           data = d, family = quasipoisson(link = "log"))
knitr::kable(data.frame(Contrast = "Restaurant versus private home", N = nrow(d),
                        Mean_ratio = result[1], Lower_95CI = result[2], Upper_95CI = result[3]),
             digits = 3, row.names = FALSE)
```

| Contrast                       |    N | Mean_ratio | Lower_95CI | Upper_95CI |
|:-------------------------------|-----:|-----------:|-----------:|-----------:|
| Restaurant versus private home | 6763 |      1.038 |      0.901 |      1.197 |

The adjusted ratio was 1.04, with a confidence interval that includes 1.
The dispersion estimate was 42.14, well above the value of 1 assumed by
ordinary Poisson regression.

## Checking the result

### Reported cause of the outbreak

I grouped causes as bacterial, viral, parasitic, chemical/toxin, or
mixed, including both confirmed and suspected causes.

Etiology coding

The
[`classify_etiology()`](https://xintongxu04.github.io/finalproject/reference/classify_etiology.md)
function groups agents by class. Unspecified `Unknown` or `Other` labels
remain unclassified, even alongside a named agent. Labels such as
`Unknown - Bacterium` retain the specified class. Multiple agents within
one class keep that class.

Code

``` r
etiology <- as.character(d$etiology_group)
etiology[is.na(etiology)] <- "Unclassified/missing"
knitr::kable(as.data.frame.matrix(table(etiology, d$setting_group)),
             caption = "Etiology class by preparation setting.")
```

|                      | Private home | Restaurant |
|:---------------------|-------------:|-----------:|
| Bacterial            |          496 |       1566 |
| Chemical/toxin       |          183 |        179 |
| Mixed classes        |            5 |         26 |
| Parasitic            |           31 |         81 |
| Unclassified/missing |           92 |       1646 |
| Viral                |          120 |       2338 |

Etiology class by preparation setting.

Code

``` r
missing_pct <- tapply(is.na(d$etiology_group), d$setting_group, mean) * 100
```

Cause was missing or unclassified in 28.2% of restaurant outbreaks and
9.9% of home outbreaks. Requiring this information removes more
restaurant records.

I refit the model in outbreaks with a classified cause, then added cause
as a covariate. The table also includes checks using only 2009–2019
records and excluding the largest outbreaks.

Code

``` r
classified <- droplevels(d[!is.na(d$etiology_group), ])
restricted_fit <- glm(model_formula, data = classified, family = quasipoisson())
etiology_fit <- glm(update(model_formula, . ~ . + etiology_group), data = classified,
                    family = quasipoisson())
pre2020 <- glm(model_formula, data = subset(d, year < 2020), family = quasipoisson())
cutoff <- unname(quantile(d$illnesses, .99))
trimmed <- glm(model_formula, data = subset(d, illnesses <= cutoff), family = quasipoisson())
models <- list("Primary" = fit, "Classified etiology, original model" = restricted_fit,
               "Classified etiology, additionally adjusted" = etiology_fit,
               "2009-2019 only" = pre2020, "Exclude counts above 99th percentile" = trimmed)
sens <- do.call(rbind, lapply(names(models), function(nm) {
  m <- models[[nm]]; v <- effect_ci(m)
  data.frame(Model = nm, N = nobs(m), Mean_ratio = v[1], Lower_95CI = v[2], Upper_95CI = v[3])
}))
knitr::kable(sens, digits = 3, row.names = FALSE)
```

| Model | N | Mean_ratio | Lower_95CI | Upper_95CI |
|:---|---:|---:|---:|---:|
| Primary | 6763 | 1.038 | 0.901 | 1.197 |
| Classified etiology, original model | 5025 | 1.233 | 1.053 | 1.442 |
| Classified etiology, additionally adjusted | 5025 | 1.028 | 0.879 | 1.204 |
| 2009-2019 only | 5665 | 1.039 | 0.891 | 1.211 |
| Exclude counts above 99th percentile | 6697 | 0.912 | 0.842 | 0.987 |

Restricting to classified causes increased the ratio; adding cause to
the model brought it back near 1. Both the selected sample and the
adjustment affected the comparison.

### Time period and large outbreaks

The 2009–2019 estimate was similar to the main result. This check leaves
out the pandemic years, when reporting may have changed.

Excluding counts above the 99th percentile (90 illnesses) gave a ratio
of 0.91 (95% CI: 0.84 to 0.99), suggesting smaller outbreaks in
restaurants in that restricted sample. I retained large outbreaks in the
main analysis, but this difference shows that they matter to the
conclusion. The residual plot also shows some outbreaks much larger than
predicted.

Code

``` r
ggplot(data.frame(fitted = fitted(fit), residual = residuals(fit, type = "pearson")),
       aes(fitted, residual)) + geom_point(alpha = .2, size = .9) +
  geom_hline(yintercept = 0, color = "#b34035") +
  labs(x = "Fitted illnesses per outbreak", y = "Pearson residual")
```

![](foodborne-outbreaks_files/figure-html/fig-outbreak-diagnostics-1.png)

Figure 2: Pearson residuals against fitted illness counts. Large
residuals remain despite adjustment.

## Discussion

The main analysis did not show a clear difference in outbreak size
between restaurants and homes. However, excluding the largest outbreaks
changed the result. Missing cause information also affected the
additional analysis.

Reporting is voluntary. Large outbreaks may be detected more often, and
reporting can differ by setting, state, and year. Records may be revised
after release ([Centers for Disease Control and Prevention
2025](#ref-NORSdata)). State and year adjustment cannot account for all
these differences. Some groups had few records, and the model assumes
independent outbreaks and the same setting ratio across groups.

The findings apply only to the selected records and settings. Broad
cause categories miss differences between specific pathogens. Without
the number of meals served or people exposed, I cannot compare an
individual’s chance of becoming ill in the two settings.

## R session

Code is available in the expandable blocks, and preparation functions
are documented on the Reference page.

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
    [1] stats     graphics  grDevices utils     datasets  methods   base

    other attached packages:
    [1] ggplot2_4.0.4      finalproject_0.0.6

    loaded via a namespace (and not attached):
     [1] vctrs_0.7.3        cli_3.6.6          knitr_1.52         rlang_1.3.0
     [5] xfun_0.62          otel_0.3.0         generics_0.1.4     S7_0.2.2
     [9] jsonlite_2.0.0     labeling_0.4.3     glue_1.8.1         htmltools_0.5.9
    [13] scales_1.4.0       rmarkdown_2.32     grid_4.5.1         tibble_3.3.1
    [17] evaluate_1.0.5     fastmap_1.2.0      yaml_2.3.12        lifecycle_1.0.5
    [21] compiler_4.5.1     dplyr_1.2.1        RColorBrewer_1.1-3 pkgconfig_2.0.3
    [25] farver_2.1.2       digest_0.6.39      R6_2.6.1           tidyselect_1.2.1
    [29] pillar_1.11.1      magrittr_2.0.5     withr_3.0.3        tools_4.5.1
    [33] gtable_0.3.6      

## References

Centers for Disease Control and Prevention. 2025. *NORS Data*.
<https://www.cdc.gov/nors/data/>.

Centers for Disease Control and Prevention. n.d. *National Outbreak
Reporting System (NORS): Dataset 5xkq-Dg7x*.
<https://data.cdc.gov/Foodborne-Waterborne-and-Related-Diseases/NORS/5xkq-dg7x/about_data>.

Dewey-Mattia, Daniel, Karunya Manikonda, Aron J. Hall, Matthew E. Wise,
and Samuel J. Crowe. 2018. “Surveillance for Foodborne Disease
Outbreaks - United States, 2009–2015.” *MMWR Surveillance Summaries* 67
(10): 1–11. <https://doi.org/10.15585/mmwr.ss6710a1>.
