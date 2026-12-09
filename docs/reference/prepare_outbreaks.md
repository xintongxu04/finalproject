# Prepare the bundled CDC outbreak records

Converts the list of records to a data frame and adds sequential
eligibility flags for foodborne outbreaks in 2009-2023, single-state/DC
geography, restaurant/home settings, and valid illness counts and
months.

## Usage

``` r
prepare_outbreaks(records)
```

## Arguments

- records:

  A list of CDC records, such as `waterborne`.

## Value

A data frame retaining all input records and inclusion flags.

## Examples

``` r
data("waterborne", package = "finalproject")
x <- prepare_outbreaks(waterborne)
table(x$setting_group[x$eligible])
#> 
#> Private home   Restaurant 
#>          927         5836 
```
