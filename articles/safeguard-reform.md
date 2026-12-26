# The Safeguard Mechanism before and after July 2023

The Safeguard Mechanism sets a baseline for the net emissions of
Australia’s largest industrial facilities. It began on 1 July 2016 and
was reformed on 1 July 2023. Since then baselines fall every year, and a
facility that stays below its baseline can earn Safeguard Mechanism
Credits (SMCs). This guide shows what can be compared across the reform
and what cannot.

## Nine years in one table

Every year has the same columns, so they can be stacked:

``` r

library(cer)
years <- do.call(rbind, lapply(2017:2025, cer_safeguard_facilities))
table(years$financial_year, years$regime)
#>          
#>           post_reform pre_reform
#>   2016-17           0        204
#>   2017-18           0        215
#>   2018-19           0        210
#>   2019-20           0        217
#>   2020-21           0        213
#>   2021-22           0        220
#>   2022-23           0        218
#>   2023-24         233          0
#>   2024-25         228          0
```

## Total emissions

From 2023-24 the CER’s file also lists facilities that the mechanism
does not cover that year but that can still earn credits. Leave them out
to match the CER’s own totals:

``` r

covered <- years[!years$eligible_only, ]
total <- aggregate(covered_emissions ~ financial_year, covered, sum)
total$million_tonnes <- round(total$covered_emissions / 1e6, 1)
total[c("financial_year", "million_tonnes")]
#>   financial_year million_tonnes
#> 1        2016-17          131.3
#> 2        2017-18          138.4
#> 3        2018-19          144.2
#> 4        2019-20          142.7
#> 5        2020-21          137.1
#> 6        2021-22          137.5
#> 7        2022-23          138.6
#> 8        2023-24          136.0
#> 9        2024-25          132.8
```

Covered emissions are a facility’s own (scope 1) emissions, with a few
exceptions, both before and after. So this series can be read across the
reform, with some care: facilities come and go as they cross the
threshold of 100,000 tonnes a year, and the rules for estimating
emissions are amended from time to time.

## Baselines

Baselines cannot be compared in the same way. Before the reform the CER
used several kinds:

``` r

table(years$type_of_baseline[years$financial_year == "2021-22"])
#> 
#>          Calculated baseline            Landfill baseline Multi-year monitoring period 
#>                          108                            4                           31 
#> Production-adjusted baseline 
#>                           77
```

They were also mostly well above what facilities emitted. Emissions less
the baseline, before any credits are used, show how much changed.
`above` counts the rows with emissions over the baseline, and
`million_tonnes` is the sum of all the gaps:

``` r

position <- function(year) {
  x <- covered[covered$financial_year == year, ]
  gap <- x$covered_emissions - x$baseline_emissions_number
  c(rows = nrow(x), no_baseline = sum(is.na(gap)), above = sum(gap > 0, na.rm = TRUE),
    million_tonnes = round(sum(gap, na.rm = TRUE) / 1e6, 1))
}
sapply(c("2021-22", "2022-23", "2023-24", "2024-25"), position)
#>                2021-22 2022-23 2023-24 2024-25
#> rows             220.0     218   221.0   209.0
#> no_baseline       31.0      25     0.0     1.0
#> above             10.0      35   148.0   148.0
#> million_tonnes   -36.2     -32    -0.1     6.5
```

In 2021-22 ten facilities were above their baseline. In each year since
the reform it has been 148. (A facility in a multi-year period is held
to its baseline over several years together. Before the reform the CER
gave no baseline for the single year in that case, which is what
`no_baseline` counts.)

## Credits

A facility above its baseline can surrender Australian Carbon Credit
Units (ACCUs) or SMCs to make up the difference. SMCs issued and SMCs
surrendered are separate columns, and should not be added together:

``` r

credits <- aggregate(cbind(smcs_issued, smcs_surrendered, accus_surrendered) ~ financial_year,
                     years[years$regime == "post_reform", ], sum, na.rm = TRUE,
                     na.action = na.pass)
credits
#>   financial_year smcs_issued smcs_surrendered accus_surrendered
#> 1        2023-24     8308823          1386610           7572381
#> 2        2024-25     6700755          2582112          10549152
```

## How fast baselines fall

In outline, a baseline is production times emissions intensity times the
*emissions reduction contribution* (ERC). By default the ERC started at
0.951 in 2023-24 and falls by 0.049 a year to 0.657 in 2029-30. For
aluminium, with the default intensity from Schedule 1 of the Safeguard
Rule:

``` r

cer_safeguard_baseline_trajectory("Aluminium", 2023, 2032)
#>    year financial_year default_emissions_intensity decline_factor baseline
#> 1  2023        2023-24                        1.94        0.95100 1.844940
#> 2  2024        2024-25                        1.94        0.90200 1.749880
#> 3  2025        2025-26                        1.94        0.85300 1.654820
#> 4  2026        2026-27                        1.94        0.80400 1.559760
#> 5  2027        2027-28                        1.94        0.75500 1.464700
#> 6  2028        2028-29                        1.94        0.70600 1.369640
#> 7  2029        2029-30                        1.94        0.65700 1.274580
#> 8  2030        2030-31                        1.94        0.62415 1.210851
#> 9  2031        2031-32                        1.94        0.59130 1.147122
#> 10 2032        2032-33                        1.94        0.55845 1.083393
```

The fall is a fixed step each year, not a percentage of the year before.
After 2029-30 the Rule has a smaller step, which leads to zero in
2049-50.

Facilities that are “trade-exposed” can apply for a slower fall:

``` r

teba <- cer_safeguard_teba_facilities()
teba[teba$status == "current", c("facility_name", "decline_rate", "erc_2024_25")][1:6, ]
#>              facility_name decline_rate erc_2024_25
#> 1      Angaston Operations         0.01        0.98
#> 2         Bell Bay Smelter         0.01        0.98
#> 3   Boyne Smelters Limited         0.01        0.98
#> 4                Dandenong         0.01        0.98
#> 6 Kwinana Alumina Refinery         0.01        0.98
#> 7    Kwinana Pigment Plant         0.01        0.98

x <- years[years$financial_year == "2024-25", ]
sum(x$teba_declared)
#> [1] 22
```

The table comes with the package and is dated. A facility whose `erc` in
the yearly data is above the default but which is not in the table gives
a warning.

## Checking against the quarterly report

The Quarterly Carbon Market Report gives units surrendered by quarter:

``` r

surrendered <- cer_qcmr_reference(measure = "safeguard_accu_surrenders")
tail(as.data.frame(surrendered)[c("quarter", "value")], 8)
#>    quarter   value
#> 28 2024-Q4  623613
#> 29 2025-Q1 6380493
#> 30 2025-Q2  172900
#> 31 2025-Q3  211222
#> 32 2025-Q4 1917208
#> 33 2026-Q1 8764299
#> 34 2026-Q2       0
#> 35 2026-Q3  134759
```

Most are surrendered in the March quarter, just before the deadline of 1
April.

A total of your own can be compared with one of these:

``` r

r <- cer_reconcile(8.8e6, quarter = "2026-Q1", measure = "safeguard_accu_surrenders")
r[c("value", "reference", "pct_diff")]
#>     value reference    pct_diff
#> 1 8800000   8764299 0.004073458
```
