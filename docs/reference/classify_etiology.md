# Classify reported outbreak etiologies into broad groups

Uses named bacterial, viral, and parasitic genera and an explicit toxin
list. Unknown/Other labels without a class return NA. Multiple agents in
one class retain that class; records spanning classes are
`Mixed classes`. A reported class such as `Unknown - Bacterium` is
classified as bacteria, but an unspecified token makes the entire record
unclassified.

## Usage

``` r
classify_etiology(x)
```

## Arguments

- x:

  Character vector of semicolon-delimited etiology labels.

## Value

Character vector of broad etiology classes, or NA.

## Examples

``` r
classify_etiology(c("Norovirus unknown", "Salmonella enterica", "Unknown"))
#> [1] "Viral"     "Bacterial" NA         
```
