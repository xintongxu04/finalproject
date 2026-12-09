# Prepare NHANES variables for the BMI and blood pressure analysis

Retains all rows so a survey design can be constructed before subsetting
adults or complete cases. The input must contain the two 2009-2012
cycles.

## Usage

``` r
prepare_nhanes(x)
```

## Arguments

- x:

  A data frame with the variables in
  [`NHANES::NHANESraw`](https://rdrr.io/pkg/NHANES/man/NHANES.html).

## Value

The input data with four-year examination weights, BMI per five units,
and flags for adults, valid design information, and complete cases.

## Examples

``` r
if (requireNamespace("NHANES", quietly = TRUE)) {
  e <- new.env()
  utils::data("NHANESraw", package = "NHANES", envir = e)
  x <- prepare_nhanes(e$NHANESraw)
  sum(x$adult & x$valid_design & x$complete_primary)
}
#> [1] 6392
```
