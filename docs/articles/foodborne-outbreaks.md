# Foodborne outbreak setting and size

## Abstract

CDC surveillance has found variation in foodborne outbreak size across
food-preparation settings ([Dewey-Mattia et al.
2018](#ref-DeweyMattia2018)). I compare restaurants and private homes
using **6763 outbreaks** reported in a single US state or DC during
2009–2023. Quasi-Poisson regression adjusting for year, season, and
state estimated a restaurant/home **mean illness count ratio of 1.04**
(95% CI: 0.90 to 1.20). The primary analysis gives no clear evidence of
a difference, although results are sensitive to excluding the largest
outbreaks. Etiology missingness differs by setting and complicates the
sensitivity analysis. Incomplete reporting and the absence of exposure
denominators mean these findings cannot establish which setting is safer
for an individual.

## Data and provenance

The original source is the CDC National Outbreak Reporting System
(NORS). State, local, and territorial health departments voluntarily
report outbreaks to CDC ([Centers for Disease Control and Prevention
2025](#ref-NORSdata)). The public data source is [NORS dataset
5xkq-dg7x](https://data.cdc.gov/Foodborne-Waterborne-and-Related-Diseases/NORS/5xkq-dg7x/about_data)
([Centers for Disease Control and Prevention, n.d.](#ref-NORSdataset)).
For foodborne outbreaks, **setting means where food was prepared**,
rather than necessarily where it was eaten.

I use the course template’s bundled `waterborne.rda` file, inspected on
December 8, 2026. Despite its name, it includes multiple transmission
modes. The file contains 66713 outbreak records as a list. It entered
the template history in commit `8c4dc6a` on November 10, 2026. The
original download date was not recorded in the supplied documentation.
The documented endpoint is
`https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json`. The source
file’s MD5 is `7e8efb51490a532ebe9982fe48d0f970`. The supplied snapshot
ends in 2023; it is not a fresh download of the continually updated CDC
database. Rendering uses the bundled snapshot, with no live query.

The unit of analysis is one outbreak. Record IDs are checked for
duplicates. Year, month, and illness count are converted from character
fields to numbers; invalid numeric strings cause an error rather than
silently disappearing.

## Selection, coding, and missingness

The main sample requires foodborne transmission, years 2009–2023, a
single named US state or DC, an eligible preparation setting, at least
two reported illnesses, and a valid month. The minimum count follows
CDC’s outbreak definition. Multistate records, territories, and unknown
geography are excluded.

The setting rule is explicit:

- Restaurant: every semicolon-separated label starts with `Restaurant:`.
- Private home: every label is `Private home/residence`,
  `Residence - Single-family home`, or `Residence - Multi-unit housing`.
- Other, unknown, blank, and mixed restaurant/home settings are
  excluded.

Multiple labels within the same comparison group are retained. Private
home is the regression reference. Year and state are categorical. Winter
is December–February, spring March–May, summer June–August, and fall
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

All 6763 setting-eligible records have valid counts and months in this
snapshot. Etiology is not required for the main model.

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

The means are larger than the medians, reflecting a long right tail. A
few large outbreaks can contribute substantially to the mean.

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

Included outbreaks span 51 state/DC jurisdictions. Counts describe
reported outbreaks in the selected sample, not outbreak incidence.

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

## Adjusted comparison

I use a log-link quasi-Poisson model, as proposed. It models the
expected illness count with a common estimated dispersion factor. There
is no offset, because the data do not provide the number of people
exposed. The exponentiated setting coefficient is a **mean count
ratio**, not an incidence-rate ratio. Confidence intervals use the
model’s estimated dispersion and residual t degrees of freedom.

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

The Pearson dispersion estimate is 42.14, showing substantial
extra-Poisson variation after adjustment. The quasi-Poisson model allows
this variation, but still assumes a particular mean-variance
relationship and independent outbreak records.

## Etiology sensitivity analysis

I group etiologies as bacterial, viral, parasitic, chemical/toxin, or
mixed classes using the documented
[`classify_etiology()`](https://xintongxu04.github.io/finalproject/reference/classify_etiology.md)
function. Multiple agents within one class retain that class. An
unspecified `Unknown` or `Other` label is unclassified, including when
it appears alongside a named agent. A label specifying a broad class,
such as `Unknown - Bacterium`, retains that class. Confirmed and
suspected etiologies are both included. This is adjustment for broad
etiology class, not each individual pathogen.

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

Etiology is unclassified or missing in 28.2% of restaurant outbreaks and
9.9% of home outbreaks. This difference makes selection into the
sensitivity analysis important.

I compare the original model in all records with the same model in
records with classified etiology, then add etiology class in that same
restricted sample.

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

Restricting to classified etiologies changes the estimate before
etiology is added to the model. Adding etiology brings the ratio back
near 1. Therefore, the change cannot be attributed to pathogen
adjustment alone; sample selection also matters. The broad classes leave
differences between specific agents unresolved.

The 2009–2019 restriction assesses sensitivity to the pandemic-era
reporting period. As an additional influence check, I exclude counts
above the sample’s 99th percentile (90 illnesses); these observations
remain in the primary analysis. This changes the population being
summarized and is not a preferred replacement analysis.

With the largest counts excluded, the mean ratio is 0.91 (95% CI: 0.84
to 0.99). This interval excludes 1 and suggests a smaller mean in
restaurants in the restricted sample. The difference from the primary
model shows sensitivity to the largest outbreaks; it should not be used
to choose a favorable result.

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

The maximum leverage is 0.376 and the largest Cook’s distance is 0.108.
Some state/year combinations are sparse; the model assumes the same
setting ratio across them. A dispersion adjustment does not fully
resolve possible dependence or model misspecification.

## Limitations and conclusion

Reporting is voluntary and incomplete. Larger or more visible outbreaks
may be detected more often, and reporting can differ across states,
years, and settings. Records can be revised after release ([Centers for
Disease Control and Prevention 2025](#ref-NORSdata)). This fixed
snapshot does not represent every foodborne illness or all current CDC
records.

The sample excludes other settings, multistate outbreaks, and records
that cannot be classified. Etiology missingness differs by setting, and
broad classes do not capture all pathogen differences. State adjustment
does not account for all local reporting practices or possible
correlation among outbreaks. Most importantly, meals served and people
exposed are unavailable. A restaurant/home comparison of outbreak size
cannot show which setting is safer for an individual.

The primary model found no clear difference in mean reported illness
count between restaurants and private homes after adjustment. The
etiology sensitivity analysis shows why both adjustment and sample
selection need attention.

## Reproducibility

Preparation functions are documented on the Reference page. The
submitted
[proposal](https://xintongxu04.github.io/finalproject/articles/proposal.md)
is unchanged; code is available in the expandable blocks.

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
