# cer

[![CRAN
status](https://www.r-pkg.org/badges/version/cer)](https://CRAN.R-project.org/package=cer)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/cer)](https://cran.r-project.org/package=cer)
[![Total
Downloads](https://cranlogs.r-pkg.org/badges/grand-total/cer)](https://CRAN.R-project.org/package=cer)
[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

An R package for data published by Australia’s [Clean Energy
Regulator](https://cer.gov.au): carbon credits, the emissions of large
industrial facilities, renewable energy, and greenhouse gas reporting.

## What is the Clean Energy Regulator?

The Clean Energy Regulator (CER) is the Australian Government agency
that runs the country’s main carbon and clean energy schemes:

- The **Australian Carbon Credit Unit (ACCU) Scheme**. Projects that
  avoid emissions or store carbon earn one ACCU for each tonne of carbon
  dioxide equivalent. Almost 200 million had been issued by the end of
  September 2026.
- The **Safeguard Mechanism**. Facilities that emit more than 100,000
  tonnes a year must keep their net emissions below a baseline, which
  has fallen each year since a reform in July 2023. In 2024-25 it
  covered 208 facilities and 132.8 million tonnes.
- The **Renewable Energy Target**. Large power stations earn large-scale
  generation certificates (LGCs), and rooftop solar and other small
  systems earn small-scale technology certificates (STCs). Electricity
  retailers have to buy and surrender both.
- The **National Greenhouse and Energy Reporting (NGER) Scheme**. Large
  companies report their emissions and energy each year.

The CER publishes data on all four under a Creative Commons licence.

## Why does this package exist?

There is no API. The data are spread over many pages, as spreadsheets
and text files whose addresses, headings and layout change from year to
year. Some examples of what that means in practice:

- The company emissions file for 2012-13 has a column headed “Corporate
  Total Energy Consumed” that holds net energy.
- The power station file for each year lists the total of every company
  as if it were a power station, so adding up the column counts
  emissions twice.
- The Safeguard file lists facilities the scheme does not cover. The CER
  leaves them out of its own totals.
- The list of accredited power stations stops at the end of last year.
  This year’s are in another file.

`cer` finds the current file, reads it, checks that it has the layout it
should have, and returns the same columns with the same meaning every
year. If the CER changes the layout in a way the package does not know,
you get an error or a warning, not a wrong number.

``` r

# Without this package: the landing page links to a year page, which
# links to the table (the first "2024-25" link is a PDF of insights)
base  <- "https://cer.gov.au"
links <- function(url) {
  rvest::html_attr(rvest::html_elements(rvest::read_html(url), "a"), "href")
}
year  <- grep("2024-25-baselines-and-emissions-data",
              links(paste0(base, "/markets/reports-and-data/safeguard-data")),
              value = TRUE)[1]
slug  <- grep("^/document/baselines-and-emissions-table-2024-25",
              links(paste0(base, year)), value = TRUE)[1]
path  <- tempfile(fileext = ".xlsx")
download.file(paste0(base, slug), path, mode = "wb")
raw   <- readxl::read_excel(path, sheet = 1)
# ... find the header row, rename columns, turn text into numbers ...

# With this package
library(cer)
cer_safeguard_facilities(2025)
```

## Installation

``` r

install.packages("cer")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/cer")
```

This page describes the development version. The version on CRAN (0.2.1)
has errors that change results: see
[NEWS](https://github.com/charlescoverdale/cer/blob/main/NEWS.md).

## Examples

The largest Safeguard facilities in 2024-25:

``` r

library(cer)

s <- cer_safeguard_facilities("2024-25")
s <- s[order(-s$covered_emissions), ]
head(as.data.frame(s)[c("facility_name", "covered_emissions", "baseline_emissions_number", "smcs_issued")], 5)
#>                                          facility_name covered_emissions baseline_emissions_number
#> 73                                   Gorgon Operations           9021856                   8543442
#> 195 Start up and Operations of the Ichthys LNG Project           6255335                   6322859
#> 159                             Port Kembla Steelworks           6061526                   6350820
#> 138                           North West Shelf Project           5750304                   4829212
#> 164         Qantas Airways Limited - National Facility           4622401                   4404094
#>     smcs_issued
#> 73            0
#> 195       67524
#> 159      289294
#> 138           0
#> 164           0

# The CER's total leaves out facilities that are listed only because they can
# still earn credits
sum(s$covered_emissions[!s$eligible_only]) / 1e6
#> [1] 132.8055
```

Carbon credits by the kind of project, over the life of the scheme:

``` r

p <- cer_accu_projects()
by_type <- aggregate(accus_total_units_issued ~ method_type, p, sum)
by_type[order(-by_type$accus_total_units_issued), ]
#>               method_type accus_total_units_issued
#> 8              Vegetation                113429176
#> 9                   Waste                 59921494
#> 6 Savanna Fire Management                 17032150
#> 3       Energy Efficiency                  3932739
#> 5    Industrial Fugitives                  3703175
#> 1             Agriculture                  3675787
#> 2          Carbon Capture                  1403427
#> 4              Facilities                  1057545
#> 7               Transport                   168114
```

Rooftop solar systems installed in three postcodes since 2011:

``` r

solar <- cer_sres_installations("solar_pv", postcode = c("2000", "3029", "4350"))
aggregate(installations ~ postcode, solar, sum)
#>   postcode installations
#> 1     2000            82
#> 2     3029         28188
#> 3     4350         18885
```

A figure from the CER’s Quarterly Carbon Market Report, as numbers:

``` r

x <- cer_qcmr("2026q3", "Figure 1.1")
tail(as.data.frame(x)[c("year", "quarter", "vegetation", "waste", "total")], 4)
#>    year quarter vegetation   waste   total
#> 56 2025      Q4    3107776 1943398 6694124
#> 57 2026      Q1    3670900  805935 5460535
#> 58 2026      Q2    2723255 1521335 5435350
#> 59 2026      Q3    5271678 1793785 8243260
```

How to cite a table, with the day it was downloaded and a digest of the
file:

``` r

cat(cer_cite(p))
#> Clean Energy Regulator. ACCU Scheme project register. Retrieved 2026-12-26 from https://cer.gov.au/document/accu-scheme-project-register-0. Licensed under CC BY 4.0. SHA-256 b2b847b906b5e919.
```

## Functions

### Data

| Function | What it gives | From |
|----|----|----|
| [`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md) | Every ACCU project: proponent, state, method, crediting period, ACCUs issued by year | 2012 |
| [`cer_accu_issuances()`](https://charlescoverdale.github.io/cer/reference/cer_accu_issuances.md) | The same, for projects whose crediting period starts between two dates | 2012 |
| [`cer_accu_relinquishments()`](https://charlescoverdale.github.io/cer/reference/cer_accu_relinquishments.md) | Projects that have given ACCUs back | 2012 |
| [`cer_accu_contracts()`](https://charlescoverdale.github.io/cer/reference/cer_accu_contracts.md) | Contracts to sell ACCUs to the government, by auction | 2015 |
| [`cer_safeguard_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_facilities.md) | Emissions, baseline, credits and net position of each Safeguard facility | 2016-17 |
| [`cer_nger_corporate()`](https://charlescoverdale.github.io/cer/reference/cer_nger_corporate.md) | Scope 1 and 2 emissions and energy of large companies | 2008-09 |
| [`cer_nger_electricity()`](https://charlescoverdale.github.io/cer/reference/cer_nger_electricity.md) | Emissions and output of each power station | 2012-13 |
| [`cer_lgc_power_stations()`](https://charlescoverdale.github.io/cer/reference/cer_lgc_power_stations.md) | Power stations accredited for the Renewable Energy Target: state, fuel, capacity | 2001 |
| [`cer_sres_installations()`](https://charlescoverdale.github.io/cer/reference/cer_sres_installations.md) | Solar panels, solar water heaters, heat pumps, batteries, wind and hydro by postcode and month | 2001 |
| [`cer_qcmr()`](https://charlescoverdale.github.io/cer/reference/cer_qcmr.md) | Any figure in the Quarterly Carbon Market Report’s workbook | 2023 Q4 |

### Tables that come with the package

Each is built from its source by a script in `data-raw/`.

| Function | What it gives |
|----|----|
| [`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md) | All 66 ACCU methods, with their dates and the law behind each |
| [`cer_method_integrity()`](https://charlescoverdale.github.io/cer/reference/cer_method_integrity.md) | What the 2022 Independent Review found on the four methods it looked at |
| [`cer_safeguard_industry_baselines()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_industry_baselines.md) | The default emissions intensity of 93 products in the Safeguard Rule |
| [`cer_safeguard_baseline_trajectory()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_baseline_trajectory.md) | How a product’s default baseline falls year by year |
| [`cer_safeguard_teba_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_teba_facilities.md) | Trade-exposed facilities whose baseline falls more slowly |
| [`cer_qcmr_reference()`](https://charlescoverdale.github.io/cer/reference/cer_qcmr_reference.md) | Quarterly headline totals from the Quarterly Carbon Market Report |

### Working with the data

| Function | What it does |
|----|----|
| [`cer_reconcile()`](https://charlescoverdale.github.io/cer/reference/cer_reconcile.md) | Compares your total with the CER’s own |
| [`cer_accu_aggregate()`](https://charlescoverdale.github.io/cer/reference/cer_accu_aggregate.md) | Splits ACCUs by the methods the Independent Review examined |
| [`cer_nger_scope()`](https://charlescoverdale.github.io/cer/reference/cer_nger_scope.md) | Picks out scope 1, scope 2 or both from an NGER table |
| [`cer_to_carbondata()`](https://charlescoverdale.github.io/cer/reference/cer_to_carbondata.md) | Gives ACCU projects the columns of `carbondata`’s registry tables |
| [`cer_method_determination()`](https://charlescoverdale.github.io/cer/reference/cer_method_determination.md), [`cer_legislative_instrument()`](https://charlescoverdale.github.io/cer/reference/cer_legislative_instrument.md) | Address of the law behind a method, or of any instrument |
| [`cer_cite()`](https://charlescoverdale.github.io/cer/reference/cer_cite.md) | A citation for a table, as text, BibTeX or APA |
| [`cer_manifest()`](https://charlescoverdale.github.io/cer/reference/cer_manifest.md), [`cer_manifest_write()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_write.md), [`cer_manifest_clear()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_clear.md) | A list of the files read this session, with a digest of each |
| [`cer_snapshot()`](https://charlescoverdale.github.io/cer/reference/cer_snapshot.md) | A date to label the session’s files with |
| [`cer_deposit_zenodo()`](https://charlescoverdale.github.io/cer/reference/cer_deposit_zenodo.md) | Puts the files read this session in a Zenodo draft, so others can repeat the work |
| [`cer_sha256()`](https://charlescoverdale.github.io/cer/reference/cer_sha256.md) | The SHA-256 digest of a file |
| [`cer_cache_info()`](https://charlescoverdale.github.io/cer/reference/cer_cache_info.md), [`cer_clear_cache()`](https://charlescoverdale.github.io/cer/reference/cer_clear_cache.md) | Looks at or clears the downloaded files |

Downloads are kept in a cache folder for a day, then fetched again.
Change that with `options(cer.cache_ttl = )`, in seconds.

## Guides

- [ACCUs and the Independent
  Review](https://charlescoverdale.github.io/cer/articles/offsets-integrity-primer.html)
- [The Safeguard Mechanism before and after July
  2023](https://charlescoverdale.github.io/cer/articles/safeguard-reform.html)
- [Scope 1 and scope 2 in NGER
  data](https://charlescoverdale.github.io/cer/articles/nger-scope-reconciliation.html)
- [Renewable energy certificates and the shortfall
  charge](https://charlescoverdale.github.io/cer/articles/ret-compliance-primer.html)
- [How the numbers are worked out and
  checked](https://charlescoverdale.github.io/cer/articles/methodology.html)

## Data source and licence

The data come from <https://cer.gov.au/markets/reports-and-data> and are
under a [Creative Commons Attribution 4.0
licence](https://cer.gov.au/about-us/our-policies/copyright). The CER
asks for one of two attributions:

- If you use the data as supplied: *Licensed from the Clean Energy
  Regulator, Commonwealth of Australia under a Creative Commons
  Attribution 4.0 licence.*
- If you change them or derive something from them: *Based on Clean
  Energy Regulator material licensed under a Creative Commons
  Attribution 4.0 licence.*

The package renames columns and turns text into numbers and dates, so
the second usually applies. The package itself is not connected with the
CER.

## Related packages

| Package | Description |
|----|----|
| [`carbondata`](https://github.com/charlescoverdale/carbondata) | Carbon markets elsewhere: the EU, UK, RGGI and California schemes, and voluntary registries |
| [`aemo`](https://github.com/charlescoverdale/aemo) | Australian Energy Market Operator: electricity prices, demand and dispatch |
| [`ato`](https://github.com/charlescoverdale/ato) | Australian Taxation Office statistics |
| [`climatekit`](https://github.com/charlescoverdale/climatekit) | Climate indices from daily weather data |
| [`readabs`](https://github.com/mattcowgill/readabs) | Australian Bureau of Statistics |
| [`readrba`](https://github.com/mattcowgill/readrba) | Reserve Bank of Australia |

## Issues

Please report bugs or requests at
<https://github.com/charlescoverdale/cer/issues>.
