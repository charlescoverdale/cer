
<!-- README.md is made from README.Rmd by vignettes/precompute.R. Edit README.Rmd. -->

# cer

<!-- badges: start -->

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
<!-- badges: end -->

Read the Australian Clean Energy Regulator’s data on emissions, carbon
credits and small renewable systems into R.

## Australia names its biggest emitters, one site at a time

Which gas plant released the most greenhouse gas last year? Which power
station? Who earned the carbon credits, and for doing what? In Australia
the answers are public, with names attached.

They come from the [Clean Energy Regulator](https://cer.gov.au) (CER),
which runs the Australian Government’s schemes to measure and cut
emissions:

- **The Safeguard Mechanism** sets a limit, called a baseline, for
  industrial sites that emit more than 100,000 tonnes a year. Since a
  reform in July 2023 the formula for baselines has a factor that falls
  every year. A baseline can still rise: in 2024-25 it did at 62 of the
  185 sites covered in both years. The
  [guide](https://charlescoverdale.github.io/cer/articles/safeguard-reform.html)
  says why
- **National Greenhouse and Energy Reporting (NGER)** makes large
  companies report their emissions and energy each year
- **The Australian Carbon Credit Unit (ACCU) Scheme** gives a project
  one credit for each tonne of emissions it avoids or stores
- **The Small-scale Renewable Energy Scheme** supports rooftop solar,
  batteries and efficient water heaters, and counts them by postcode

The files are free, but each has a trap:

- **Emissions are listed more than once.** The power station file for
  2024-25 also has a total for each company, and lists a station once
  for each partner in a joint venture. Add up the column in the CSV file
  and you get 279.0 million tonnes. The right answer is 135.8
- **Some sites are listed but not covered.** The Safeguard file for
  2024-25 has 19 rows for sites that the scheme did not cover that year,
  but that could still earn credits. The CER leaves them out of its own
  totals
- **Names and places change.** Each year’s file is at a new address, and
  the headings, the columns and the lines above them differ between
  years

`cer` finds the right file, reads it, marks the rows that would mislead
you, and gives every year the same columns. If the CER changes the
layout of a file, you get an error or a warning, not a table with holes
in it.

## How is this different from what already exists?

You can download the files yourself. For the Safeguard Mechanism in one
year that looks like this:

``` r
# Without cer
# ... open the CER's Safeguard page, find the page for 2024-25, copy the file's address ...
download.file(address, "safeguard.xlsx", mode = "wb")
raw <- readxl::read_excel("safeguard.xlsx", skip = 3)
# ... rename 23 columns, turn "N/A" into missing values and text into numbers,
# mark the sites that are not covered, start again for a year with other headings ...

# With cer
sites <- cer_safeguard_facilities("2024-25")
```

A search of R-universe, which includes everything on CRAN, finds no
other package for the CER’s data.
[readabs](https://CRAN.R-project.org/package=readabs) reads statistics
from the Australian Bureau of Statistics, and
[aemo](https://CRAN.R-project.org/package=aemo) reads electricity prices
and demand from the market operator.

## Installation

``` r
install.packages("cer")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/cer")
```

This page describes the development version. **The version on CRAN gives
wrong results for several functions**: the [change
log](https://charlescoverdale.github.io/cer/news/) lists them.

## Examples

Five questions, from the largest gas plant down to the battery in a
garage.

### 1. Who are the biggest emitters?

``` r
library(cer)

sites <- cer_safeguard_facilities("2024-25")
sites <- sites[!sites$eligible_only, ]     # only the sites that the scheme covered
sites <- sites[order(-sites$covered_emissions), ]

data.frame(site = sites$facility_name, state = sites$state_territory_of_operation,
           million_tonnes = round(sites$covered_emissions / 1e6, 1))[1:6, ]
#>                                                 site    state million_tonnes
#> 1                                  Gorgon Operations       WA            9.0
#> 2 Start up and Operations of the Ichthys LNG Project       NT            6.3
#> 3                             Port Kembla Steelworks      NSW            6.1
#> 4                           North West Shelf Project       WA            5.8
#> 5         Qantas Airways Limited - National Facility National            4.6
#> 6                              Wheatstone Operations       WA            4.0
```

The largest is Gorgon, a gas project in Western Australia. An airline is
on the list too: Qantas counts as one “national facility”. The top 20
made 49 per cent of the emissions of all 208 sites.

### 2. Do the limits bite?

Every year has the same columns, so you can stack them and count the
sites that emitted more than their baseline:

``` r
years <- do.call(rbind, lapply(2017:2025, cer_safeguard_facilities))
over <- years[!years$eligible_only & !is.na(years$baseline_emissions_number) &
                years$covered_emissions > years$baseline_emissions_number, ]
sites_over <- tapply(over$facility_name, over$financial_year, function(x) length(unique(x)))

par(mar = c(2.5, 4, 2.5, 0.5), las = 1, bty = "l")
at <- barplot(sites_over, col = rep(c("#9fb4c7", "#1f4e79"), c(7, 2)), border = NA,
              ylim = c(0, 180), ylab = "Number of sites", axisnames = FALSE)
axis(1, at, names(sites_over), tick = FALSE, line = -0.5, cex.axis = 0.9)
box()
text(at, sites_over, sites_over, pos = 3)
title("Sites that emitted more than their baseline", adj = 0, font.main = 1)
legend("topleft", c("Before the reform", "After"), fill = c("#9fb4c7", "#1f4e79"), border = NA, bty = "n")
```

<img src="man/figures/README-bite-1.png" alt="Bar chart of the number of sites above their Safeguard baseline in each year from 2016-17 to 2024-25"  />

They do now. Before the reform at most 35 sites a year were over. In
2024-25 it was 148. The CER says 141, which is that number without the 7
sites that have several years to get under their baseline. (Before the
reform, sites that were held to a baseline over several years together
had none for a single year, and are not counted.) Being over has a
price: a site can hand in credits to cover the difference, and 13.4
million were handed in for 2024-25. The
[guide](https://charlescoverdale.github.io/cer/articles/safeguard-reform.html)
goes further into what changed and what can be compared.

### 3. Where do the credits come from?

``` r
projects <- cer_accu_projects()

credits <- aggregate(accus_total_units_issued ~ method_type, projects, sum)
credits$share_pct <- round(100 * proportions(credits$accus_total_units_issued), 1)
credits[order(-credits$share_pct), ][1:5, ]
#>               method_type accus_total_units_issued share_pct
#> 8              Vegetation                113429176      55.5
#> 9                   Waste                 59921494      29.3
#> 6 Savanna Fire Management                 17032150       8.3
#> 3       Energy Efficiency                  3932739       1.9
#> 1             Agriculture                  3675787       1.8
```

More than half of all the credits issued since the scheme began went to
vegetation projects. 32 per cent went to one kind, “human-induced
regeneration” of native forest. How much forest those projects really
brought back is disputed: see the study by Macintosh and others, the
comment on it by Moore and others, and the reply, under [Academic
references](#academic-references).

### 4. How dirty is each kind of power?

``` r
stations <- cer_nger_electricity("2024-25")
stations <- stations[!stations$repeated, ]  # listed again for a second partner

fuel <- aggregate(cbind(mwh = electricity_production_mwh, tonnes = total_scope_1_emissions_t_co2_e) ~ primary_fuel,
                  stations, sum)
fuel$tonnes_per_mwh <- round(fuel$tonnes / fuel$mwh, 2)
fuel[order(-fuel$mwh), ][1:6, ]
#>    primary_fuel      mwh   tonnes tonnes_per_mwh
#> 4    Black Coal 92758988 82379619           0.89
#> 15         Wind 35227768    50730           0.00
#> 5    Brown Coal 30457378 37053130           1.22
#> 9           Gas 26406610 14392167           0.55
#> 13        Solar 16759750    15150           0.00
#> 10        Hydro 13999477     6037           0.00
```

Coal made 56 per cent of the electricity that these companies reported,
and 88 per cent of the emissions. `primary_fuel` is only a station’s
main source, and the emissions are everything the station released, so
wind and solar are not quite zero.

### 5. How fast are batteries spreading?

``` r
batteries <- cer_sres_installations("battery")
month <- tapply(batteries$installations, format(batteries$month, "%Y-%m"), sum)
month <- month[month > 0]

par(mar = c(2.5, 4, 2.5, 0.5), las = 1, bty = "l")
at <- barplot(month / 1000, col = "#4f7942", border = NA, axisnames = FALSE,
              ylim = c(0, 1.15 * max(month) / 1000), ylab = "Thousand a month")
box()
show <- substr(names(month), 6, 7) %in% c("01", "04", "07", "10")
axis(1, at[show], format(as.Date(paste0(names(month)[show], "-01")), "%b %Y"), tick = FALSE, line = -0.5)
title("Batteries installed under the scheme, by month of installation", adj = 0, font.main = 1)
```

<img src="man/figures/README-batteries-1.png" alt="Bar chart of batteries installed each month under the Small-scale Renewable Energy Scheme since July 2025"  />

Batteries joined the scheme in July 2025. By the latest file, 620,004
had been installed, 4,951 of them in postcode 2765 alone. April 2026 was
the busiest month, just before the [support for each kilowatt
hour](https://cer.gov.au/schemes/renewable-energy-target/small-scale-renewable-energy-scheme/small-scale-renewable-energy-systems/solar-batteries)
of capacity fell in May. The last few months will rise: an installation
has a year to claim its certificates, and is counted when it does.

## Functions

| Source | What it covers | From |
|----|----|----|
| [ACCU project register](https://cer.gov.au/markets/reports-and-data/accu-project-and-contract-register) | Every carbon credit project | 2012 |
| [Safeguard data](https://cer.gov.au/markets/reports-and-data/safeguard-data) | Large industrial sites | 2016-17 |
| [NGER data](https://cer.gov.au/markets/reports-and-data/annual-nger-data-publication) | Large companies | 2008-09 |
|  | Power stations | 2012-13 |
| [Small-scale installation data](https://cer.gov.au/markets/reports-and-data/small-scale-installation-postcode-data) | Solar panels, batteries, hot water, small wind and hydro, by postcode | 2001 |

### Carbon credits

| Function | Description |
|----|----|
| `cer_accu_projects()` | The project register: who, where, by what method, and credits issued each year |
| `cer_accu_methods()` | All 66 methods a project could use, with the dates and law of each |

### Safeguard Mechanism

| Function | Description |
|----|----|
| `cer_safeguard_facilities()` | Emissions, baseline and credits of each site |
| `cer_safeguard_industry_baselines()` | The default emissions per unit of 93 products, from the Safeguard Rule |
| `cer_safeguard_baseline_trajectory()` | How a product’s default falls year by year |

### Companies and power stations

| Function                 | Description                                      |
|--------------------------|--------------------------------------------------|
| `cer_nger_corporate()`   | Emissions and energy of each large company       |
| `cer_nger_electricity()` | Emissions, output and fuel of each power station |

### Small renewable systems

| Function | Description |
|----|----|
| `cer_sres_installations()` | Installations or capacity by postcode and month, for six technologies |

### Saved files

| Function            | Description                            |
|---------------------|----------------------------------------|
| `cer_clear_cache()` | Delete the files the package has saved |

### Good to know

- **Saved files.** Downloads are kept in
  `tools::R_user_dir("cer", "cache")` and used for a day.
  `options(cer.cache_ttl = 168)` keeps them for a week (it is in hours),
  and `options(cer.cache_dir = "path")` saves elsewhere
- **When the CER’s site is down,** you get the saved copy and a warning
  with its date
- **Financial years** run from July to June. `2025`, `"2024-25"` and
  `"2024/25"` all mean the year that ended in June 2025. Only
  `cer_safeguard_baseline_trajectory()` counts by the year they start in
- **New data** come out by the end of February for companies and power
  stations, and by the middle of April for the Safeguard Mechanism. The
  project register and the counts of small systems are updated through
  the year
- **Old data change too.** The CER corrects past years, so the same call
  can give slightly different totals later
- **Tonnes** are of carbon dioxide or its equivalent in other gases
- **Scope 1** is what a site releases itself. **Scope 2** comes from the
  electricity it buys, so one company’s scope 2 is a power station’s
  scope 1. Don’t add them up across companies
- **NGER is not the whole country.** Farming, forestry, private cars and
  homes are not in it
- **Company data stop at a threshold:** 125,000 tonnes in 2008-09,
  87,500 in 2009-10 and 50,000 since. Fewer companies in the early years
  does not mean fewer emissions
- **Tables that come with the package,** from the Safeguard Rule and the
  Federal Register of Legislation, were built on 28 December 2026. For
  legal purposes read the law itself

## Academic references

- Best, R., Burke, P. J. and Nishitateno, S. (2019). Evaluating the
  effectiveness of Australia’s Small-scale Renewable Energy Scheme for
  rooftop solar. *Energy Economics*, 84, 104475.
  [doi:10.1016/j.eneco.2019.104475](https://doi.org/10.1016/j.eneco.2019.104475).
  Uses postcode data to measure how much the subsidy raised the uptake
  of solar panels.
- Brain, T. L., Harris, S. J. and Kelly, B. F. J. (2026). Cap-and-trade
  frameworks for reducing fossil fuel emissions: insight from
  Australia’s safeguard mechanism and its impact on the coal sector.
  *Climate Policy*.
  [doi:10.1080/14693062.2026.2683087](https://doi.org/10.1080/14693062.2026.2683087).
  Works out how baselines will move for each coal mine, and finds the
  incentive to cut emissions too weak. Most open-pit mines are due a
  rising baseline.
- Macintosh, A., Butler, D., Larraondo, P., Evans, M. C., Ansell, D.,
  Waschka, M., Fensham, R., Eldridge, D., Lindenmayer, D., Gibbons, P.
  and Summerfield, P. (2024). Australian human-induced native forest
  regeneration carbon offset projects have limited impact on changes in
  woody vegetation cover and carbon removals. *Communications Earth &
  Environment*, 5, 149.
  [doi:10.1038/s43247-024-01313-x](https://doi.org/10.1038/s43247-024-01313-x).
  Compares 182 projects with the land next to them. Finds little
  regrowth, and that other causes explain most of the change.
- Moore, T., O’Reilly-Nugent, A., Clarke, K. and Waters, C. (2025).
  National-scale datasets underestimate vegetation recovery in
  Australian human-induced native forest regeneration carbon
  sequestration projects. *Communications Earth & Environment*, 6, 802.
  [doi:10.1038/s43247-025-02725-z](https://doi.org/10.1038/s43247-025-02725-z).
  A comment on the study above. Says that the national maps of tree
  cover it uses miss part of the regrowth. Both articles state their
  authors’ interests in carbon markets.
- Macintosh, A., Evans, M. C., Butler, D., Larraondo, P., Waschka, M.,
  Eldridge, D., Lindenmayer, D., Gibbons, P., Fensham, R. and Ansell, D.
  (2025). Reply to: National-scale datasets underestimate vegetation
  recovery in Australian human-induced native forest regeneration carbon
  sequestration projects. *Communications Earth & Environment*, 6, 803.
  [doi:10.1038/s43247-025-02726-y](https://doi.org/10.1038/s43247-025-02726-y).
  The answer to that comment.

## Related packages

| Package | What it adds |
|----|----|
| [aemo](https://github.com/charlescoverdale/aemo) | Electricity prices, demand and the output of each generator in eastern and southern Australia |
| [carbondata](https://github.com/charlescoverdale/carbondata) | Carbon markets elsewhere: the European Union, the United Kingdom, California and the north-east of the United States |
| [climatekit](https://github.com/charlescoverdale/climatekit) | Climate indices from daily weather data |
| [readabs](https://CRAN.R-project.org/package=readabs) | Statistics from the Australian Bureau of Statistics |
| [ozmaps](https://CRAN.R-project.org/package=ozmaps) | Maps of Australia and its states |

## Licence

The package is under the MIT licence and is not connected with the CER.
The CER publishes its data under a [Creative Commons Attribution 4.0
licence](https://cer.gov.au/about-us/our-policies/copyright). The
package renames columns and turns text into numbers, so the attribution
to use is:

> Based on Clean Energy Regulator material licensed under a Creative
> Commons Attribution 4.0 licence.

The tables of methods and of default emissions come from Australian law,
also under a [Creative Commons Attribution 4.0
licence](https://www.legislation.gov.au/terms-of-use). Based on content
from the Federal Register of Legislation at 28 December 2026. For the
latest information on Australian Government legislation please go to
<https://www.legislation.gov.au>.

Please report problems at [GitHub
Issues](https://github.com/charlescoverdale/cer/issues).

## Keywords

Australia, Clean Energy Regulator, greenhouse gas emissions, Safeguard
Mechanism, NGER, carbon credits, ACCU, power stations, rooftop solar,
home batteries, postcodes
