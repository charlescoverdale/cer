# Emissions and output of power stations

Electricity produced and greenhouse gas emissions of each power station
in the National Greenhouse and Energy Reporting (NGER) scheme, for one
financial year. A site counts as a power station if making electricity
is its main activity.

## Usage

``` r
cer_nger_electricity(year = NULL, facility = NULL, totals = FALSE)
```

## Source

Clean Energy Regulator, Annual NGER data publication,
<https://cer.gov.au/markets/reports-and-data/annual-nger-data-publication>.
Licensed under CC BY 4.0. The scheme is set up by the *National
Greenhouse and Energy Reporting Act 2007*.

## Arguments

- year:

  A financial year, as the year it ends in (`2025`) or as text
  (`"2024-25"`), from 2012-13. `NULL`, the default, gives the newest.

- facility:

  Text to look for in the name of the power station, ignoring case.
  Several are matched as "any of". `NULL` keeps everything.

- totals:

  `TRUE` to include the rows with company totals.

## Value

A data frame with one row per power station and company that reports it
(see
[`print.cer_tbl()`](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)):

- `reporting_entity` (the company), `facility_name`;

- `type`: `"F"` for a power station, `"FA"` for a group of small ones
  reported together (to 2016-17), `"C"` for a company total;

- `state`, `grid_connected` (`"On"` or `"Off"`), `grid`, `primary_fuel`;

- `electricity_production_gj`, `electricity_production_mwh`: the same
  output in gigajoules and in megawatt hours, including what the station
  used itself;

- `total_scope_1_emissions_t_co2_e`, `total_scope_2_emissions_t_co2_e`,
  `total_emissions_t_co2_e`: tonnes of carbon dioxide equivalent;

- `emission_intensity_t_co2_e_mwh`: scope 1 emissions per megawatt hour,
  rounded by the Regulator to two decimals;

- `important_notes`, `financial_year`;

- `repeated`: `TRUE` if an earlier row has the same station with the
  same figures.

The files for 2012-13 and 2013-14 do not give the state, megawatt hours,
intensity, grid or fuel, which are missing for those years.

## Adding up

Leave out the rows where `repeated` is `TRUE` first. A power station
that belongs to a joint venture is listed once for each partner that
reports it, with the same figures every time, and a message names those
stations. In 2024-25 the other rows give the Regulator's own total,
135,821,941 tonnes of scope 1 emissions. All rows give 139,521,017,
because Callide C is there twice.

The Regulator's files also have a total for each company. Those rows are
left out unless `totals = TRUE`, and the grand totals at the end of some
files always are.

## See also

Other company and power station emissions:
[`cer_nger_corporate()`](https://charlescoverdale.github.io/cer/reference/cer_nger_corporate.md)

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try({
  e <- cer_nger_electricity(2025)
  e <- e[!e$repeated, ]
  tapply(e$electricity_production_mwh, e$primary_fuel, sum)
})
options(op)
# }
```
