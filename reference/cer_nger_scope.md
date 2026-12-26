# Choose a scope of emissions

Adds one column, `emissions_t_co2e`, with the scope you ask for, and
says in the table which scope it is. This is to avoid adding up the
wrong one.

## Usage

``` r
cer_nger_scope(
  x,
  scope = c("1_plus_2", "1", "2_location", "2_market"),
  col_pattern = NULL
)
```

## Source

Clean Energy Regulator, NGER reporting data and registers,
<https://cer.gov.au/markets/reports-and-data/nger-reporting-data-and-registers>.

## Arguments

- x:

  A table from
  [`cer_nger_corporate()`](https://charlescoverdale.github.io/cer/reference/cer_nger_corporate.md)
  or
  [`cer_nger_electricity()`](https://charlescoverdale.github.io/cer/reference/cer_nger_electricity.md).

- scope:

  `"1_plus_2"` (the default, with location-based scope 2), `"1"`,
  `"2_location"` or `"2_market"`. The last is for companies only.

- col_pattern:

  For a table from elsewhere: a regular expression that matches the name
  of the one column to use. Say what it holds with `scope`, or the
  `scope` column will be missing.

## Value

`x` as a data frame, with `emissions_t_co2e` (tonnes of carbon dioxide
equivalent), `scope` and `scope_source_column` added, and
`market_based_coverage` for `"2_market"`.

## Details

- **Scope 1** is what a company or facility emits itself.

- **Scope 2** is what was emitted to make the electricity, heat or steam
  it bought. The *location-based* figure uses the average for the
  state's grid, and every reporter has to give it. The *market-based*
  figure takes account of contracts and certificates for renewable
  electricity. It is voluntary, has been published since 2023-24, and
  few companies give it.

## Market-based figures

These are in a file of their own, which is downloaded and matched on the
company's number. Companies that did not report one are missing, not
zero. A company may have used the method for only some of its
facilities. `market_based_coverage` gives the Regulator's note on that,
so check it before comparing the two methods.

## See also

Other nger:
[`cer_nger_corporate()`](https://charlescoverdale.github.io/cer/reference/cer_nger_corporate.md),
[`cer_nger_electricity()`](https://charlescoverdale.github.io/cer/reference/cer_nger_electricity.md)

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try({
  x <- cer_nger_corporate(2025)
  sum(cer_nger_scope(x, "1")$emissions_t_co2e)
  market <- cer_nger_scope(x, "2_market")
  sum(!is.na(market$emissions_t_co2e))
})
options(op)
# }
```
