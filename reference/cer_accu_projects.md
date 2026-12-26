# ACCU Scheme project register

Every project in the Clean Energy Regulator's register of the Australian
Carbon Credit Unit (ACCU) Scheme, with its proponent, method, location,
crediting period and the ACCUs issued to it in each financial year.

## Usage

``` r
cer_accu_projects(
  state = NULL,
  method = NULL,
  status = c("all", "active", "completed", "revoked")
)
```

## Source

Clean Energy Regulator, ACCU project and contract register,
<https://cer.gov.au/markets/reports-and-data/accu-project-and-contract-register>.
Licensed under CC BY 4.0. The scheme is set up by the *Carbon Credits
(Carbon Farming Initiative) Act 2011*.

## Arguments

- state:

  Australian states to keep, as codes or names (`"NSW"`,
  `c("VIC", "Queensland")`). A project in several states is kept if any
  of them matches. The 44 or so projects listed as "Nation Wide" are
  only in the full register. `NULL` keeps everything.

- method:

  Text to look for in the method's title, ignoring case, such as
  `"savanna"` or `"landfill gas"`. Several are matched as "any of".

- status:

  `"all"` (the default), `"active"`, `"completed"` or `"revoked"`. The
  register marks revoked projects. This package calls the others
  completed once their crediting period has ended, and active before
  that.

## Value

A
[cer_tbl](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)
with one row per project. The columns are the register's own, in lower
case with underscores, plus:

- `method_name`: the method's name without its legal wrapping;

- `chubb_recommendation`: the number of the recommendation that the
  Independent Review of ACCUs made about the method, if it made one (see
  [`cer_method_integrity()`](https://charlescoverdale.github.io/cer/reference/cer_method_integrity.md));

- `status`: see above;

- `accus_relinquished`: ACCUs handed back, adding the two columns the
  register gives for Kyoto and non-Kyoto units.

Issued ACCUs are in `accus_total_units_issued`.

## Details

The Regulator updates the register about once a month and keeps no
earlier versions. The file is kept for a day and then downloaded again:
see
[`cer_clear_cache()`](https://charlescoverdale.github.io/cer/reference/cer_clear_cache.md).

## See also

Other accu:
[`cer_accu_aggregate()`](https://charlescoverdale.github.io/cer/reference/cer_accu_aggregate.md),
[`cer_accu_contracts()`](https://charlescoverdale.github.io/cer/reference/cer_accu_contracts.md),
[`cer_accu_issuances()`](https://charlescoverdale.github.io/cer/reference/cer_accu_issuances.md),
[`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md),
[`cer_accu_relinquishments()`](https://charlescoverdale.github.io/cer/reference/cer_accu_relinquishments.md),
[`cer_method_determination()`](https://charlescoverdale.github.io/cer/reference/cer_method_determination.md),
[`cer_method_integrity()`](https://charlescoverdale.github.io/cer/reference/cer_method_integrity.md)

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try({
  nt <- cer_accu_projects(state = "NT", method = "savanna")
  sum(nt$accus_total_units_issued)
})
options(op)
# }
```
