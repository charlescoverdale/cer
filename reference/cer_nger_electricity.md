# Emissions and output of power stations

Electricity produced and emissions of each power station that has to
report under the National Greenhouse and Energy Reporting (NGER) scheme.

## Usage

``` r
cer_nger_electricity(year = NULL, facility = NULL, totals = FALSE)
```

## Source

Clean Energy Regulator, NGER reporting data and registers,
<https://cer.gov.au/markets/reports-and-data/nger-reporting-data-and-registers>.
Licensed under CC BY 4.0.

## Arguments

- year:

  A financial year, as the year it ends in (`2025`) or as text
  (`"2024-25"`), from 2012-13. `NULL`, the default, gives the newest.

- facility:

  Text to look for in the name of the power station, ignoring case.
  Several are matched as "any of".

- totals:

  `TRUE` to include the rows with company totals.

## Value

A
[cer_tbl](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)
with one row per power station: `reporting_entity`, `facility_name`,
`type`, `state`, `electricity_production_gj`,
`electricity_production_mwh`, `total_scope_1_emissions_t_co2_e`,
`total_scope_2_emissions_t_co2_e`, `total_emissions_t_co2_e`,
`emission_intensity_t_co2_e_mwh`, `grid_connected` (`"On"` or `"Off"`),
`grid`, `primary_fuel`, `important_notes` and `financial_year`.

The files for 2012-13 and 2013-14 do not give the state, megawatt hours,
intensity, grid or fuel, which are missing for those years.

## Totals

The Regulator's files mix three kinds of row: power stations (`type` is
`"F"`), groups of small ones reported together (`"FA"`, up to 2016-17),
and the total for each company (`"C"`). Adding up a column of the raw
file counts everything twice. This function returns the power stations
and groups, whose sum is right, unless `totals = TRUE`. The grand totals
at the end of some files are always left out.

## See also

Other nger:
[`cer_nger_corporate()`](https://charlescoverdale.github.io/cer/reference/cer_nger_corporate.md),
[`cer_nger_scope()`](https://charlescoverdale.github.io/cer/reference/cer_nger_scope.md)

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try({
  e <- cer_nger_electricity(2025)
  tapply(e$electricity_production_mwh, e$primary_fuel, sum)
})
options(op)
# }
```
