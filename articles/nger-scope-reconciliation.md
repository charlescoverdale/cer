# Scope 1 and scope 2 in NGER data

Australian companies above a certain size report their emissions each
year under the National Greenhouse and Energy Reporting (NGER) Scheme.
The Clean Energy Regulator publishes two tables from it: one of
companies, and one of power stations. This guide shows how to add them
up without counting anything twice.

## The two scopes

- **Scope 1** is what a company emits itself, for example by burning
  coal in its own power station.
- **Scope 2** is what others emitted to make the electricity, heat or
  steam it bought.

The scheme does not cover scope 3, which is everything else along the
supply chain.

``` r

library(cer)
companies <- cer_nger_corporate(2025)
nrow(companies)
#> [1] 398

largest <- companies[order(-companies$total_scope_1_emissions_t_co2_e), ]
head(as.data.frame(largest)[1:4], 5)
#>                    organisation_name identifying_details total_scope_1_emissions_t_co2_e
#> 1                 AGL ENERGY LIMITED         74115061375                        30439497
#> 2   ENERGYAUSTRALIA HOLDINGS LIMITED         57101876135                        17580946
#> 3       STANWELL CORPORATION LIMITED         37078848674                        16229932
#> 4              ORIGIN ENERGY LIMITED         30000051696                        15797721
#> 5 CHEVRON AUSTRALIA HOLDINGS PTY LTD         60098079344                        13067963
#>   total_scope_2_emissions_t_co2_e
#> 1                          247661
#> 2                          247152
#> 3                           51049
#> 4                         2251143
#> 5                            1354
```

[`cer_nger_scope()`](https://charlescoverdale.github.io/cer/reference/cer_nger_scope.md)
picks out one scope and says in the table which it is:

``` r

sum(cer_nger_scope(companies, "1")$emissions_t_co2e) / 1e6
#> [1] 294.6245
sum(cer_nger_scope(companies, "2_location")$emissions_t_co2e) / 1e6
#> [1] 68.83115
sum(cer_nger_scope(companies, "1_plus_2")$emissions_t_co2e) / 1e6
#> [1] 363.4557
```

The first figure can be used as a total for these companies. The third
cannot. The coal burned to supply a smelter is scope 1 for the power
station and scope 2 for the smelter, so adding both scopes over all
companies counts some emissions twice. Use the sum of the two for a
single company, not for the country.

## Two ways to work out scope 2

The location-based figure uses the average emissions of the state’s
grid. All companies report it. The market-based figure takes account of
contracts and certificates for renewable electricity. It is voluntary,
and has been published since 2023-24:

``` r

market <- cer_nger_scope(companies, "2_market")
sum(!is.na(market$emissions_t_co2e))
#> [1] 34

both <- market[!is.na(market$emissions_t_co2e), ]
both <- both[order(-both$total_scope_2_emissions_t_co2_e), ]
head(data.frame(company = both$organisation_name,
                location = both$total_scope_2_emissions_t_co2_e,
                market = both$emissions_t_co2e,
                all_covered = both$market_based_coverage), 5)
#>                                       company location market            all_covered
#> 1 ENDEAVOUR ENERGY NETWORK MANAGEMENT PTY LTD   599102      6                    Yes
#> 2                         SNOWY HYDRO LIMITED   549788 551887                    Yes
#> 3                              NEXTDC LIMITED   358353 345432 No (94% of facilities)
#> 4                        GOLDEN M NSW PTY LTD   271801 272880                    Yes
#> 5                    AURIZON HOLDINGS LIMITED   270624 212443                    Yes
```

Look at the last column before comparing the two. A company may have
used the market-based method for only some of its facilities. Companies
that did not report a market-based figure are missing, not zero.

## Power stations

Electricity is the one industry where the CER publishes the emissions of
each facility from this scheme:

``` r

stations <- cer_nger_electricity(2025)
nrow(stations)
#> [1] 670
sum(stations$total_scope_1_emissions_t_co2_e) / 1e6
#> [1] 139.521

top <- stations[order(-stations$total_scope_1_emissions_t_co2_e), ]
head(as.data.frame(top)[c("facility_name", "state", "total_scope_1_emissions_t_co2_e",
                          "emission_intensity_t_co2_e_mwh")], 5)
#>                       facility_name state total_scope_1_emissions_t_co2_e
#> 29  Loy Yang Power Station and Mine   VIC                        16180757
#> 387           Eraring Power Station   NSW                        13500225
#> 13          Bayswater Power Station   NSW                        13289625
#> 220          Yallourn Power Station   VIC                        11017527
#> 411        Loy Yang B Power Station   VIC                         9854846
#>     emission_intensity_t_co2_e_mwh
#> 29                            1.18
#> 387                           0.87
#> 13                            0.87
#> 220                           1.35
#> 411                           1.15
```

The CER’s file has a row with the total for each company among the power
stations.
[`cer_nger_electricity()`](https://charlescoverdale.github.io/cer/reference/cer_nger_electricity.md)
leaves those out, because with them every tonne is counted twice. They
can be put back, to compare the two tables:

``` r

all <- as.data.frame(cer_nger_electricity(2025, totals = TRUE))
table(all$type)
#> 
#>   C   F 
#> 139 670

company <- all[all$type == "C", ]
i <- match(largest$organisation_name, company$reporting_entity)
compare <- data.frame(company = largest$organisation_name,
                      everything = largest$total_scope_1_emissions_t_co2_e,
                      power_stations = company$total_scope_1_emissions_t_co2_e[i])
head(compare, 8)
#>                              company everything power_stations
#> 1                 AGL ENERGY LIMITED   30439497       30386801
#> 2   ENERGYAUSTRALIA HOLDINGS LIMITED   17580946       17580897
#> 3       STANWELL CORPORATION LIMITED   16229932       16229863
#> 4              ORIGIN ENERGY LIMITED   15797721       15071919
#> 5 CHEVRON AUSTRALIA HOLDINGS PTY LTD   13067963             NA
#> 6  PIONEER SAIL HOLDINGS PTY LIMITED   10456586       10454855
#> 7                 C S ENERGY LIMITED   10412812       10412812
#> 8          WOODSIDE ENERGY GROUP LTD    8178233             NA
```

For AGL nearly all scope 1 emissions come from power stations. A missing
value means that the second table has no company of exactly that name.

## Comparing years

``` r

years <- c(2009, 2013, 2017, 2021, 2025)
totals <- t(sapply(years, function(y) {
  d <- cer_nger_corporate(y)
  c(year = y, companies = nrow(d),
    scope_1 = round(sum(d$total_scope_1_emissions_t_co2_e, na.rm = TRUE) / 1e6, 1),
    net_energy = sum(!is.na(d$net_energy_consumed_gj)),
    total_energy = sum(!is.na(d$total_energy_consumed_gj)))
}))
totals
#>      year companies scope_1 net_energy total_energy
#> [1,] 2009       233   345.0          0          232
#> [2,] 2013       410   308.8        409            0
#> [3,] 2017       405   336.1        405            0
#> [4,] 2021       409   314.9        409            0
#> [5,] 2025       398   294.6        398            0
```

The last two columns count the companies with each kind of energy
figure. The CER published total energy at first and net energy later.
They are different things, so the package keeps them in separate columns
and does not join them into one series. The file for 2012-13 calls its
figure “total”, but it is net.

The number of companies changes because only those above a threshold are
published, and the rules for estimating emissions are amended from time
to time.
