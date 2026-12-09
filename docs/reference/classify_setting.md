# Classify food-preparation settings

A semicolon-delimited record is retained only if every setting belongs
to the same comparison group. Missing, unknown, other, and mixed
settings return NA. Restaurant labels must start with `Restaurant:`.

## Usage

``` r
classify_setting(x)
```

## Arguments

- x:

  Character vector of CDC setting labels.

## Value

Character vector containing `Private home`, `Restaurant`, or NA.

## Examples

``` r
classify_setting(c("Private home/residence", "Restaurant: Buffet", "Unknown"))
#> [1] "Private home" "Restaurant"   NA            
```
