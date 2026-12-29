# Emissions and energy use of companies

Greenhouse gas emissions and energy use of each company, or group of
companies, that the National Greenhouse and Energy Reporting (NGER)
scheme makes public, for one financial year.

## Usage

``` r
cer_nger_corporate(year = NULL)
```

## Source

Clean Energy Regulator, Annual NGER data publication,
<https://cer.gov.au/markets/reports-and-data/annual-nger-data-publication>.
Licensed under CC BY 4.0. The scheme is set up by the *National
Greenhouse and Energy Reporting Act 2007*.

## Arguments

- year:

  A financial year, as the year it ends in (`2025`) or as text
  (`"2024-25"`), from 2008-09. `NULL`, the default, gives the newest.

## Value

A data frame with one row per company or group (see
[`print.cer_tbl()`](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)):

- `organisation_name`;

- `identifying_details`: the company's ABN or ACN, as text without
  spaces;

- `total_scope_1_emissions_t_co2_e`, `total_scope_2_emissions_t_co2_e`:
  tonnes of carbon dioxide equivalent. Scope 2 is the location-based
  figure, which every company has to report;

- `net_energy_consumed_gj`, `total_energy_consumed_gj`: gigajoules, one
  of them missing;

- `important_notes`: the Regulator's remarks, such as why a figure is
  withheld;

- `financial_year`.

The Regulator has two more files for recent years, which are not read:
holders of a reporting transfer certificate, and the market-based scope
2 emissions that some companies also report.

## Do not add companies up to a national total

Scope 1 emissions come from a company's own sites. Scope 2 emissions
come from making the electricity that it buys, so they are also the
scope 1 emissions of a power station, which may belong to another
company. A joint venture can be in the figures of more than one partner:
`important_notes` says so for Callide C in 2024-25. The scheme also
leaves out farming, forestry, homes and private cars.

## Comparing years

Every year has the same columns, though the Regulator has renamed them
several times. Three things did change:

- a company is only listed if its scope 1 and scope 2 emissions together
  reach a threshold. It was 125,000 tonnes in 2008-09, 87,500 in 2009-10
  and has been 50,000 since;

- up to 2011-12 the energy figure is total energy consumed. From 2012-13
  it is net, which leaves out energy that was turned into another kind.
  They are in separate columns. (The 2012-13 file calls its figure
  "total". The Regulator's page for that year says that it is net.);

- company numbers are only given from 2013-14.

## See also

Other company and power station emissions:
[`cer_nger_electricity()`](https://charlescoverdale.github.io/cer/reference/cer_nger_electricity.md)

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try({
  x <- cer_nger_corporate(2025)
  x <- x[order(-x$total_scope_1_emissions_t_co2_e), ]
  head(x[c("organisation_name", "total_scope_1_emissions_t_co2_e")])
})
options(op)
# }
```
