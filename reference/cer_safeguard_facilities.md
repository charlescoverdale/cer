# Australia's largest emitters and their limits

Emissions, baseline and credits of each facility under the Safeguard
Mechanism, for one financial year. The Mechanism sets a limit, called a
baseline, for industrial sites that emit more than 100,000 tonnes of
carbon dioxide equivalent a year. If a facility emits more than its
baseline, its operator has to make up the difference, for example by
surrendering carbon credits.

## Usage

``` r
cer_safeguard_facilities(year = NULL)
```

## Source

Clean Energy Regulator, Safeguard data,
<https://cer.gov.au/markets/reports-and-data/safeguard-data>. Licensed
under CC BY 4.0. The Mechanism is set up by the *National Greenhouse and
Energy Reporting Act 2007* and the *National Greenhouse and Energy
Reporting (Safeguard Mechanism) Rule 2015*.

## Arguments

- year:

  A financial year, as the year it ends in (`2025`) or as text
  (`"2024-25"`), from 2016-17. `NULL`, the default, gives the newest.

## Value

A data frame with one row per facility (see
[`print.cer_tbl()`](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)).
If the operator changed during the year there is a row for each. Amounts
are tonnes of carbon dioxide equivalent, or units (one unit is one
tonne).

- `facility_name`, `responsible_emitter` (the operator),
  `responsible_emitter_abn_acn` (to 2022-23),
  `state_territory_of_operation`, `anzsic` (industry, from 2023-24);

- `type_of_baseline`: to 2022-23, in that year's own words;

- `erc`: the emissions reduction contribution, from 2023-24. This is the
  factor in the formula for the baseline that falls every year;

- `baseline_emissions_number`, `covered_emissions`,
  `borrowing_adjustment_amount`;

- `accus_issued`, `accus_deemed_surrendered`, `accus_surrendered`,
  `smcs_surrendered`: Australian carbon credit units (ACCUs) and
  Safeguard Mechanism credit units (SMCs);

- `net_emissions_number`: covered emissions plus ACCUs issued, less
  units surrendered or deemed surrendered;

- `net_position_number`: net emissions less the baseline, so a facility
  above its baseline has a positive number;

- `smcs_issued`: credits earned by staying below the baseline, and
  `units_relinquished`;

- `mymp_baseline_number`, `cumulative_mymp_net_emissions_number`,
  `cumulative_mymp_net_position_number`, `mymp_start_date`,
  `mymp_end_date`: for multi-year monitoring periods;

- `excess_emissions_start_date`, `excess_emissions_end_date`: to
  2022-23;

- `ghg_carbon_dioxide`, `ghg_methane`, `ghg_nitrous_oxide`, `ghg_other`:
  covered emissions by gas, from 2023-24;

- `notes`, `financial_year`;

- `regime`: `"pre_reform"` or `"post_reform"`;

- `eligible_only`: `TRUE` for a facility that is only listed because it
  can earn credits (section 58B of the Rule), which the Regulator says
  in `notes`;

- `teba_declared`: `TRUE` if the facility has a trade-exposed
  baseline-adjusted determination for the year, which makes its `erc`
  fall more slowly. This comes from a list in the package. If a
  facility's `erc` says that it should be in the list and it is not,
  this is missing, with a warning.

## What is counted

Covered emissions are a facility's direct (scope 1) emissions, with a
few exceptions. Power stations connected to the main grids are not here,
because one limit covers all of them together: see
[`cer_nger_electricity()`](https://charlescoverdale.github.io/cer/reference/cer_nger_electricity.md)
for their emissions.

From 2023-24 the table also lists facilities that are below the
threshold and can still earn credits. The Regulator leaves them out of
its totals. Keep the rows where `eligible_only` is `FALSE` to do the
same: in 2024-25 that gives its 208 facilities and 132.8 million tonnes.

## Comparing years

Every year has the same columns, so years can be stacked with
[`rbind()`](https://rdrr.io/r/base/cbind.html). Columns that the
Regulator did not publish in a year are missing throughout. The
Mechanism was reformed on 1 July 2023, and `regime` says which side of
that a year is on. Baselines were set by different rules before and
after. Since the reform the formula has a factor that falls every year,
`erc`. A baseline can still rise, for example when a site produces more.
See
[`vignette("safeguard-reform", package = "cer")`](https://charlescoverdale.github.io/cer/articles/safeguard-reform.md).

## Multi-year monitoring periods

A facility in such a period is held to its baseline over several years
together. For 2017-18 to 2022-23 the Regulator then gives no baseline or
net emissions for the single year, and both are missing.

## See also

Other Safeguard Mechanism:
[`cer_safeguard_baseline_trajectory()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_baseline_trajectory.md),
[`cer_safeguard_industry_baselines()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_industry_baselines.md)

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try({
  s <- cer_safeguard_facilities(2025)
  s <- s[order(-s$covered_emissions), ]
  head(s[c("facility_name", "covered_emissions", "baseline_emissions_number")])
})
options(op)
# }
```
