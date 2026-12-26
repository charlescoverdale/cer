# Carbon abatement contract register

The Commonwealth's contracts to buy ACCUs, from the auctions held since
April 2015.

## Usage

``` r
cer_accu_contracts(auction = NULL)
```

## Source

Clean Energy Regulator, ACCU project and contract register,
<https://cer.gov.au/markets/reports-and-data/accu-project-and-contract-register>.
Licensed under CC BY 4.0.

## Arguments

- auction:

  Auctions to keep, by the month they were held: `"2023-03"`, `"Mar-23"`
  or `"March 2023"`. The register gives no auction numbers. `NULL` keeps
  everything.

## Value

A
[cer_tbl](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)
with one row per contract. Volumes are in ACCUs and periods in years.
`auction_date` is the first of the month, since the register gives only
the month.

## See also

Other accu:
[`cer_accu_aggregate()`](https://charlescoverdale.github.io/cer/reference/cer_accu_aggregate.md),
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
try({
  k <- cer_accu_contracts(auction = "2023-03")
  sum(k$original_volume_of_abatement_committed_under_contract)
})
options(op)
# }
```
