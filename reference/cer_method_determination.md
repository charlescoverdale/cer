# Address of the law behind an ACCU method

The page on the Federal Register of Legislation for a method's newest
version, or the version of a given year.

## Usage

``` r
cer_method_determination(method, year = NULL)
```

## Arguments

- method:

  The method's name, or enough of it to pick out one, as listed by
  [`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md).
  `"HIR"` and `"CCS"` also work, for human-induced regeneration and
  carbon capture and storage.

- year:

  The year in the method's title, or `NULL` for the newest version,
  preferring one that is in force.

## Value

The address, as text.

## See also

Other accu:
[`cer_accu_aggregate()`](https://charlescoverdale.github.io/cer/reference/cer_accu_aggregate.md),
[`cer_accu_contracts()`](https://charlescoverdale.github.io/cer/reference/cer_accu_contracts.md),
[`cer_accu_issuances()`](https://charlescoverdale.github.io/cer/reference/cer_accu_issuances.md),
[`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md),
[`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md),
[`cer_accu_relinquishments()`](https://charlescoverdale.github.io/cer/reference/cer_accu_relinquishments.md),
[`cer_method_integrity()`](https://charlescoverdale.github.io/cer/reference/cer_method_integrity.md)

## Examples

``` r
cer_method_determination("HIR")
cer_method_determination("Plantation Forestry")
cer_method_determination("Plantation Forestry", year = 2017)
```
