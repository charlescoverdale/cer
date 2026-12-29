# The Safeguard Mechanism before and after July 2023

The Safeguard Mechanism limits the net emissions of Australia’s largest
industrial facilities. Each has a limit, called a baseline. The scheme
began on 1 July 2016 and was reformed on 1 July 2023. Since then the
formula for a baseline has a factor that falls every year. That does not
make every baseline fall: the last section says why. A facility that
stays below its baseline can earn credits. This guide shows what can be
compared across the reform and what cannot.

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

## Emissions can be compared, with care

From 2023-24 the file also lists facilities that the scheme does not
cover that year but that can still earn credits. Leave them out to match
the Regulator’s own totals:

``` r

covered <- years[!years$eligible_only, ]
total <- aggregate(covered_emissions ~ financial_year, covered, sum)
total$million_tonnes <- round(total$covered_emissions / 1e6, 1)
total$facilities <- as.vector(tapply(covered$facility_name, covered$financial_year,
                                     function(x) length(unique(x))))
total[c("financial_year", "facilities", "million_tonnes")]
#>   financial_year facilities million_tonnes
#> 1        2016-17        203          131.3
#> 2        2017-18        211          138.4
#> 3        2018-19        210          144.2
#> 4        2019-20        215          142.7
#> 5        2020-21        212          137.1
#> 6        2021-22        219          137.5
#> 7        2022-23        218          138.6
#> 8        2023-24        219          136.0
#> 9        2024-25        208          132.8
```

Covered emissions are what a facility releases itself (scope 1), with a
few exceptions, both before and after the reform. Two things move the
total apart from real cuts: facilities come and go as they cross the
threshold of 100,000 tonnes a year, and the Regulator corrects past
years.

## Baselines cannot

Before the reform there were several kinds of baseline:

``` r

table(years$type_of_baseline[years$financial_year == "2021-22"])
#> 
#>          Calculated baseline            Landfill baseline Multi-year monitoring period 
#>                          108                            4                           31 
#> Production-adjusted baseline 
#>                           77
```

Most were well above what facilities emitted. Taking the baseline away
from emissions, before any credits are used, shows how much changed. In
this table `above` counts the rows with emissions over the baseline, and
`million_tonnes` adds up the gaps of all rows that have a baseline, so
it is negative when there is room to spare:

``` r

position <- function(year) {
  x <- covered[covered$financial_year == year, ]
  gap <- x$covered_emissions - x$baseline_emissions_number
  c(rows = nrow(x), no_baseline = sum(is.na(gap)), above = sum(gap > 0, na.rm = TRUE),
    million_tonnes = round(sum(gap, na.rm = TRUE) / 1e6, 1))
}
p <- sapply(c("2021-22", "2022-23", "2023-24", "2024-25"), position)
p
#>                2021-22 2022-23 2023-24 2024-25
#> rows             220.0     218   221.0   209.0
#> no_baseline       31.0      25     0.0     1.0
#> above             10.0      35   148.0   148.0
#> million_tonnes   -36.2     -32    -0.1     6.5
```

In 2021-22, 10 rows were above their baseline. In 2024-25 it was 148. A
row is a facility, or part of its year if the operator changed.

`no_baseline` before the reform counts facilities in a multi-year
monitoring period. They are held to their baseline over two or three
years together, and the Regulator then gives no baseline for a single
year. In 2024-25 it is one facility that has none, for the reason given
in `notes`.

## Credits

A facility above its baseline can hand in Australian carbon credit units
(ACCUs) or Safeguard Mechanism credit units (SMCs). SMCs earned and SMCs
handed in are separate columns, and should not be added together. Some
ACCUs count as handed in without being so, and have their own column,
`accus_deemed_surrendered`:

``` r

after <- years[years$regime == "post_reform", ]
credits <- aggregate(cbind(smcs_issued, smcs_surrendered, accus_surrendered,
                           accus_deemed_surrendered) ~ financial_year,
                     after, sum, na.rm = TRUE, na.action = na.pass)
credits
#>   financial_year smcs_issued smcs_surrendered accus_surrendered accus_deemed_surrendered
#> 1        2023-24     8308823          1386610           7572381                    41969
#> 2        2024-25     6700755          2582112          10549152                   282530
```

For 2024-25 that makes 10.8 million ACCUs and 2.6 million SMCs, the
figures the Regulator gives. The deadline is 1 April after the end of
the year.

## What falls every year, and what can rise

In outline, a baseline is production, times emissions for each unit
produced, times the *emissions reduction contribution* (ERC). By default
the ERC was 0.951 in 2023-24 and falls by 0.049 a year to 0.657 in
2029-30. For aluminium, with the default emissions from Schedule 1 of
the Safeguard Rule:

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
2049-50. The Regulator calls the rates after June 2030 indicative,
because they will be set in blocks of five years.

Trade-exposed facilities can apply for a slower fall, which lasts three
years. `teba_declared` marks them, and `erc` shows the difference:

``` r

x <- years[years$financial_year == "2024-25", ]
table(erc = x$erc, trade_exposed = x$teba_declared)
#>          trade_exposed
#> erc       FALSE TRUE
#>   0.902     206    0
#>   0.90892     0    1
#>   0.93449     0    1
#>   0.941       0    4
#>   0.98        0   16
```

In 2024-25 the default was 0.902, and 22 facilities had a higher one.

The ERC fell at every facility that is in both years since the reform.
Baselines did not:

``` r

baselines <- function(year) {
  x <- covered[covered$financial_year == year & !is.na(covered$baseline_emissions_number), ]
  tapply(x$baseline_emissions_number, x$facility_name, sum)
}
first <- baselines("2023-24")
second <- baselines("2024-25")
both <- intersect(names(first), names(second))
change <- sign(second[both] - first[both])
table(factor(change, -1:1, c("lower", "the same", "higher")))
#> 
#>    lower the same   higher 
#>      113       10       62
```

More production raises a baseline. The way that emissions for each unit
are set can raise it too. A facility that was already operating starts
from its own emissions, and moves to the default for its product in
steps: the default had a weight of 10 per cent in 2023-24 and 20 per
cent in 2024-25, and has 100 per cent from 2029-30 (section 13 of the
Rule). If a facility emits far less for each unit than the default, that
step can outweigh the fall in the ERC. Baselines that would come to less
than 100,000 tonnes are, as a rule, raised to that number, which is why
some stay the same.
