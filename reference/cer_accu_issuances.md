# ACCUs issued to each project

The project register cut down to who has been issued what: ACCUs issued,
handed back, and the difference.

## Usage

``` r
cer_accu_issuances(method = NULL, project_id = NULL, from = NULL, to = NULL)
```

## Source

Clean Energy Regulator, ACCU project and contract register,
<https://cer.gov.au/markets/reports-and-data/accu-project-and-contract-register>.
Licensed under CC BY 4.0.

## Arguments

- method:

  Text to look for in the method's title, ignoring case.

- project_id:

  Project identifiers, such as `"ERF101930"`.

- from, to:

  Dates. Projects whose crediting period overlaps the time between them
  are kept.

## Value

A
[cer_tbl](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)
with one row per project: `project_id`, `project_name`,
`project_proponent`, `method_name`, `method_type`, `project_location`,
`status`, `crediting_period_start_date`, `crediting_period_end_date`,
`accus_total_units_issued`, `accus_relinquished` and `accus_net`.

## Details

`from` and `to` choose projects by their crediting period, not ACCUs by
the date they were issued. For ACCUs issued in one year, use the
`units_issued_in_financial_year` columns of
[`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md).

## See also

Other accu:
[`cer_accu_aggregate()`](https://charlescoverdale.github.io/cer/reference/cer_accu_aggregate.md),
[`cer_accu_contracts()`](https://charlescoverdale.github.io/cer/reference/cer_accu_contracts.md),
[`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md),
[`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md),
[`cer_accu_relinquishments()`](https://charlescoverdale.github.io/cer/reference/cer_accu_relinquishments.md),
[`cer_method_determination()`](https://charlescoverdale.github.io/cer/reference/cer_method_determination.md),
[`cer_method_integrity()`](https://charlescoverdale.github.io/cer/reference/cer_method_integrity.md)

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try(head(cer_accu_issuances(method = "savanna")))
options(op)
# }
```
