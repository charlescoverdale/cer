# Carbon credit projects

Every project in the Clean Energy Regulator's register of the Australian
Carbon Credit Unit (ACCU) Scheme, with its proponent, method, location,
crediting period and the ACCUs issued to it in each financial year. One
ACCU stands for one tonne of carbon dioxide equivalent, stored or not
emitted.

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
  of them matches. Projects listed as "Nation Wide" are only in the full
  register. `NULL` keeps everything.

- method:

  Text to look for in the title of the method, ignoring case, such as
  `"savanna"` or `"landfill gas"`. Several are matched as "any of". See
  [`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md)
  for the titles.

- status:

  `"all"` (the default), `"active"`, `"completed"` or `"revoked"`. The
  register marks revoked projects. This package calls the others
  completed once their crediting period has ended, and active before
  that.

## Value

A data frame with one row per project (see
[`print.cer_tbl()`](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)).
The columns are the register's own, in lower case with underscores,
plus:

- `method_name`: the method's name without its legal wrapping;

- `status`: see above;

- `accus_relinquished`: ACCUs handed back, adding the two columns the
  register gives for Kyoto and non-Kyoto units.

All ACCUs issued are in `accus_total_units_issued`.

## Details

The register is replaced at the same address when it is updated, so save
a copy if you need to repeat your work.

## See also

Other carbon credits:
[`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md)

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try({
  fires <- cer_accu_projects(state = "NT", method = "savanna")
  sum(fires$accus_total_units_issued)
})
options(op)
# }
```
