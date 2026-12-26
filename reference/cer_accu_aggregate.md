# Split ACCUs by the methods the Independent Review examined

Adds up projects and ACCUs for the four methods the Independent Review
looked at, and for all others together. Useful because human-induced
regeneration alone is a large part of the total.

## Usage

``` r
cer_accu_aggregate(
  x,
  value_col = "accus_total_units_issued",
  warn_contested_pct = NULL
)
```

## Arguments

- x:

  Projects from
  [`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md)
  or
  [`cer_accu_issuances()`](https://charlescoverdale.github.io/cer/reference/cer_accu_issuances.md).

- value_col:

  The column to add up. By default `"accus_total_units_issued"`.

- warn_contested_pct:

  No longer used.

## Value

A data frame with `method_group`, `projects`, the total of `value_col`
(named with `_sum` on the end) and `share_pct`, largest first.

## See also

Other accu:
[`cer_accu_contracts()`](https://charlescoverdale.github.io/cer/reference/cer_accu_contracts.md),
[`cer_accu_issuances()`](https://charlescoverdale.github.io/cer/reference/cer_accu_issuances.md),
[`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md),
[`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md),
[`cer_accu_relinquishments()`](https://charlescoverdale.github.io/cer/reference/cer_accu_relinquishments.md),
[`cer_method_determination()`](https://charlescoverdale.github.io/cer/reference/cer_method_determination.md),
[`cer_method_integrity()`](https://charlescoverdale.github.io/cer/reference/cer_method_integrity.md)

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try(cer_accu_aggregate(cer_accu_projects()))
options(op)
# }
```
