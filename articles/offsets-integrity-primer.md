# ACCUs and the Independent Review

One Australian Carbon Credit Unit (ACCU) stands for one tonne of carbon
dioxide equivalent, stored or not emitted. How sure one can be of that
tonne depends on the method the project follows. This guide shows how to
split the total by method.

## What the Independent Review looked at

In December 2022 a panel chaired by Ian Chubb reported to the government
on the integrity of the scheme. It looked closely at four methods:

``` r

library(cer)
r <- cer_method_integrity()
r[c("method", "recommendation", "page")]
#>                       method recommendation page
#> 1 Human-induced regeneration              8   20
#> 2      Avoided deforestation              9   24
#> 3               Landfill gas             10   24
#> 4 Carbon capture and storage             NA   25
r$finding
#> [1] "Sound: it meets the Offsets Integrity Standards. Projects should be shown to conform to the method's intent before more ACCUs are issued."
#> [2] "No new projects should be registered under the method. New methods to keep native vegetation should be considered."                       
#> [3] "Baselines of new projects, and of extended crediting periods, should slope upwards."                                                      
#> [4] "No recommendation."
```

It did not rank methods, and it said nothing about most of them. A
method that is not in this table has not been cleared or criticised by
the Review.

## How much of the total they are

``` r

projects <- cer_accu_projects()
nrow(projects)
#> [1] 3144
cer_accu_aggregate(projects)
#>                 method_group projects accus_total_units_issued_sum  share_pct
#> 1 Human-induced regeneration      529                     64734659 31.6824179
#> 2               Landfill gas      169                     53456056 26.1624473
#> 3          All other methods     2381                     48250272 23.6146340
#> 4      Avoided deforestation       64                     36479193 17.8536360
#> 5 Carbon capture and storage        1                      1403427  0.6868648
```

The two largest groups are over half of all ACCUs. So a claim about
“ACCUs” as a whole is largely a claim about human-induced regeneration
and landfill gas.

Each project also says which of the Review’s recommendations applies to
its method:

``` r

table(projects$chubb_recommendation, useNA = "ifany")
#> 
#>    8    9   10 <NA> 
#>  529   64  169 2382
```

## The argument over regeneration

Human-induced regeneration is the largest method and the most disputed.
The Review found it sound, if projects are shown to conform to its
intent. Macintosh et al. (2024) analysed 182 projects and found limited
evidence of regeneration in the areas credited. Moore et al. (2025) say
the national datasets used in that study underestimate the recovery, and
Macintosh et al. (2025) reply. The help for
[`cer_method_integrity()`](https://charlescoverdale.github.io/cer/reference/cer_method_integrity.md)
has the references. If your result depends on these credits, show it
with and without them.

## Methods end, but projects go on

A method is a law with a start and, often, an end. A project registered
before a method ended can go on earning ACCUs.

``` r

m <- cer_accu_methods()
table(m$in_force)
#> 
#> FALSE  TRUE 
#>    54    12
m[grepl("Human-Induced", m$method), c("commenced", "ended", "instrument")]
#>     commenced      ended  instrument
#> 41 2010-07-01 2023-10-01 F2013L01189
```

No project has been able to start under the regeneration method since 1
October 2023, but the ones that had are still earning. The register has
two columns for each financial year, because the scheme has issued two
kinds of ACCU (`kaccus` and `nkaccus`), so add both:

``` r

hir <- as.data.frame(projects[grepl("Human-Induced", projects$method_name), ])
issued <- function(year) {
  columns <- grep(paste0("units_issued_in_financial_year_", year), names(hir))
  sum(hir[columns], na.rm = TRUE)
}
sapply(c("2022_23", "2023_24", "2024_25", "2025_26"), issued)
#> 2022_23 2023_24 2024_25 2025_26 
#> 5237146 6242228 7680096 9320517
```

## The law itself

``` r

cer_method_determination("HIR")
#> [1] "https://www.legislation.gov.au/F2013L01189/latest/text"
cer_method_determination("Avoided Deforestation")
#> [1] "https://www.legislation.gov.au/F2015L00347/latest/text"
```

These lead to the Federal Register of Legislation, which has the full
text of each method.

## Reference

Chubb, I., Bennett, A., Gorring, A. and Hatfield-Dodds, S. (2022).
*Independent Review of ACCUs: Final Report*. Department of Climate
Change, Energy, the Environment and Water, Canberra.
<https://www.dcceew.gov.au/climate-change/emissions-reduction/independent-review-accus>
