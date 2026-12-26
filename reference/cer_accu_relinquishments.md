# ACCUs handed back by each project

Projects that have relinquished ACCUs, for example after a reversal of
stored carbon or because too many were issued.

## Usage

``` r
cer_accu_relinquishments(project_id = NULL)
```

## Source

Clean Energy Regulator, ACCU project and contract register,
<https://cer.gov.au/markets/reports-and-data/accu-project-and-contract-register>.
Licensed under CC BY 4.0.

## Arguments

- project_id:

  Project identifiers, or `NULL` for every project.

## Value

The same columns as
[`cer_accu_issuances()`](https://charlescoverdale.github.io/cer/reference/cer_accu_issuances.md),
for projects with `accus_relinquished` above zero.

## See also

Other accu:
[`cer_accu_aggregate()`](https://charlescoverdale.github.io/cer/reference/cer_accu_aggregate.md),
[`cer_accu_contracts()`](https://charlescoverdale.github.io/cer/reference/cer_accu_contracts.md),
[`cer_accu_issuances()`](https://charlescoverdale.github.io/cer/reference/cer_accu_issuances.md),
[`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md),
[`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md),
[`cer_method_determination()`](https://charlescoverdale.github.io/cer/reference/cer_method_determination.md),
[`cer_method_integrity()`](https://charlescoverdale.github.io/cer/reference/cer_method_integrity.md)

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try(cer_accu_relinquishments())
options(op)
# }
```
