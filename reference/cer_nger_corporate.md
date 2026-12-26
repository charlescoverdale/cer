# Emissions and energy use of companies

Scope 1 and scope 2 emissions and energy use of each company, or group
of companies, that has to publish them under the National Greenhouse and
Energy Reporting (NGER) scheme. Only those above a threshold are
published.

## Usage

``` r
cer_nger_corporate(year = NULL)
```

## Source

Clean Energy Regulator, NGER reporting data and registers,
<https://cer.gov.au/markets/reports-and-data/nger-reporting-data-and-registers>.
Licensed under CC BY 4.0.

## Arguments

- year:

  A financial year, as the year it ends in (`2025`) or as text
  (`"2024-25"`), from 2008-09. `NULL`, the default, gives the newest.

## Value

A
[cer_tbl](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)
with one row per company or group:

- `organisation_name`;

- `identifying_details`: the company's ABN or ACN, as text without
  spaces;

- `total_scope_1_emissions_t_co2_e`, `total_scope_2_emissions_t_co2_e`:
  tonnes of carbon dioxide equivalent. Scope 2 is location-based: see
  [`cer_nger_scope()`](https://charlescoverdale.github.io/cer/reference/cer_nger_scope.md);

- `net_energy_consumed_gj`, `total_energy_consumed_gj`: gigajoules, one
  of them missing;

- `important_notes`: the reason, if a company's figures are withheld;

- `financial_year`.

## Comparing years

The Regulator has changed the names of the columns several times. This
function gives every year the same ones. Two things did change:

- up to 2011-12 the energy figure is total energy consumed, and from
  2012-13 it is net energy consumed, which leaves out energy that was
  turned into another kind. They are in separate columns. (The 2012-13
  file calls its figure "total", but the Regulator's page for that year
  says that it is net, and the figures agree with the page.);

- company numbers are only given from 2013-14.

Do not add companies up to get a national total. Scope 2 emissions of
one company are scope 1 emissions of a power station that may belong to
another.

## See also

Other nger:
[`cer_nger_electricity()`](https://charlescoverdale.github.io/cer/reference/cer_nger_electricity.md),
[`cer_nger_scope()`](https://charlescoverdale.github.io/cer/reference/cer_nger_scope.md)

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
