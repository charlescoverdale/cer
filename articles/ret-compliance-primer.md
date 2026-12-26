# Renewable energy certificates and the shortfall charge

Australia’s Renewable Energy Target works through two kinds of
certificate:

- **Large-scale generation certificates (LGCs)** go to accredited power
  stations, one for each megawatt hour of renewable electricity.
- **Small-scale technology certificates (STCs)** go to the owners of
  small systems, such as rooftop solar, batteries and heat pumps, or to
  the installer or agent they assign them to. The number depends on the
  place, the date and the size of the system.

Electricity retailers and some large users (“liable entities”) have to
buy and surrender both kinds.

## Power stations

``` r

library(cer)
stations <- cer_lgc_power_stations()
nrow(stations)
#> [1] 3621
```

Eight coal power stations are on the list for burning biomass, with
their whole capacity. The CER says that they are not to be counted:

``` r

skip <- grepl("not counted", stations$comment)
sum(skip)
#> [1] 8
sum(stations$installed_capacity[skip])
#> [1] 12494

counted <- stations[!skip, ]
mw <- tapply(counted$installed_capacity, counted$fuel_source_s, sum)
sort(round(mw), decreasing = TRUE)[1:4]
#>   Solar    Wind   Hydro Biomass 
#>   18385   17125    7764    1869
```

## Small systems

Batteries have been part of the scheme since July 2025:

``` r

battery <- cer_sres_installations("battery")
tail(aggregate(installations ~ month, battery, sum), 6)
#>         month installations
#> 12 2026-06-01         30570
#> 13 2026-07-01         33230
#> 14 2026-08-01         30496
#> 15 2026-09-01         31856
#> 16 2026-10-01         30857
#> 17 2026-11-01         17553

kwh <- cer_sres_installations("battery", measure = "capacity")
sum(kwh$capacity_kwh) / sum(battery$installations)
#> [1] 27.85005
```

The last line is the average usable size of a battery, in kilowatt
hours. The newest months will rise, because owners have a year to create
their certificates.

## How many certificates a retailer needs

Each year the government sets two percentages: the renewable power
percentage for LGCs and the small-scale technology percentage for STCs.
For 2026 they are
[16.67%](https://cer.gov.au/schemes/renewable-energy-target/renewable-energy-target-liability-and-exemptions/renewable-power-percentage)
and
[11.67%](https://cer.gov.au/schemes/renewable-energy-target/renewable-energy-target-liability-and-exemptions/small-scale-technology-percentage).
Take a retailer that buys 10 million megawatt hours, with no exemptions:

``` r

bought <- 10e6
lgcs <- bought * 0.1667
stcs <- bought * 0.1167
c(lgcs = lgcs, stcs = stcs)
#>    lgcs    stcs 
#> 1667000 1167000
```

## If it falls short

The
[charge](https://cer.gov.au/schemes/renewable-energy-target/renewable-energy-target-liability-and-exemptions/certificate-shortfall)
is AUD 65 for each LGC or STC not surrendered, and it is not tax
deductible. For LGCs there is an exception: a shortfall of less than 10%
can be carried forward to the next year at no charge. STCs are
surrendered every quarter, and a shortfall cannot be carried forward.

``` r

charge <- function(required, surrendered, carry_forward) {
  short <- max(0, required - surrendered)
  if (carry_forward && short < 0.1 * required) 0 else 65 * short
}

# 67,000 LGCs short is 4%, so it can wait a year
charge(lgcs, 1600000, carry_forward = TRUE)
#> [1] 0

# 267,000 short is 16%, so the charge is due on all of it
charge(lgcs, 1400000, carry_forward = TRUE)
#> [1] 17355000

# STCs have no such allowance
charge(stcs, 1100000, carry_forward = FALSE)
#> [1] 4355000
```

This leaves out late fees, interest and refunds. The CER’s page above
has the details.

## Checking a total

The Quarterly Carbon Market Report gives the number of rooftop solar
systems by quarter. The postcode data should come close:

``` r

solar <- cer_sres_installations("solar_pv")
before <- cer_sres_installations("solar_pv", by = "total")
total <- sum(before$period_2001_2010) +
  sum(solar$installations[solar$month < as.Date("2026-10-01")])

cer_reconcile(total, quarter = "2026-Q3", measure = "sres_cumulative_solar_installations")[c("value", "reference", "pct_diff")]
#>     value reference     pct_diff
#> 1 4581143   4587731 -0.001436004
```
