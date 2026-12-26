# Functions that have been removed

These stop with an explanation.

## Usage

``` r
cer_nger_climate_active(...)

cer_international_comparator(...)
```

## Arguments

- ...:

  Ignored.

## Value

Nothing. They always stop.

## Details

- `cer_nger_climate_active()` renamed columns and marked the result as
  ready for Climate Active. The names were this package's own, not a
  Climate Active format, and no NGER table had the columns it looked
  for, so it renamed nothing. Use
  [`cer_nger_scope()`](https://charlescoverdale.github.io/cer/reference/cer_nger_scope.md).

- `cer_international_comparator()` gave one rounded price for each of
  six carbon markets, with no date or exact source. For prices with
  sources, use the carbondata package.
