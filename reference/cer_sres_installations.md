# Rooftop solar, batteries and water heaters by postcode

Small systems installed under the Small-scale Renewable Energy Scheme
(SRES) in each postcode and month since January 2011, as a number of
systems or as capacity.

## Usage

``` r
cer_sres_installations(
  technology = c("solar_pv", "swh", "heat_pump", "battery", "wind", "hydro"),
  postcode = NULL,
  measure = c("installations", "capacity"),
  by = c("month", "total")
)
```

## Source

Clean Energy Regulator, Small-scale installation postcode data,
<https://cer.gov.au/markets/reports-and-data/small-scale-installation-postcode-data>.
Licensed under CC BY 4.0. The scheme is set up by the *Renewable Energy
(Electricity) Act 2000*.

## Arguments

- technology:

  One of `"solar_pv"` (solar panels, the default), `"swh"` (solar water
  heaters), `"heat_pump"` (air source heat pump water heaters),
  `"battery"` (from July 2025), `"wind"` or `"hydro"`.

- postcode:

  Postcodes to keep. They are text of four digits, and `800` is read as
  `"0800"`. `NULL` keeps all.

- measure:

  `"installations"` (the default) for the number of systems, or
  `"capacity"`. The Regulator gives no capacity for water heaters and
  heat pumps.

- by:

  `"month"` (the default), or `"total"` for one row per postcode.

## Value

A
[cer_tbl](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md).
With `by = "month"` it has one row per postcode and month: `postcode`,
`month` (its first day) and the figure. With `by = "total"` it has one
row per postcode: `postcode`, `period_2001_2010` (which the Regulator
only gives as a total) and the figure for all years.

The name of the figure says what it is: `installations`, `capacity_kw`,
or for batteries `capacity_kwh`, the energy they can store. For wind and
hydro, months with no installations anywhere in Australia are left out.
A few systems are under postcode `"0000"`, which is not a real one.

## What the figures count

A system is counted once certificates have been created for it. The
Regulator says that this includes upgrades and replacements, and that
systems no longer in use are not taken off, so a total is not the number
of systems working today. Owners have 12 months to create certificates,
so figures for this year and last year will go on rising.

## See also

Other renewable energy:
[`cer_lgc_power_stations()`](https://charlescoverdale.github.io/cer/reference/cer_lgc_power_stations.md)

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try({
  solar <- cer_sres_installations("solar_pv", by = "total")
  head(solar[order(-solar$installations), ])

  cer_sres_installations("battery", postcode = "2000", measure = "capacity")
})
options(op)
# }
```
