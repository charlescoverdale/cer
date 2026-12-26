# Emissions and baselines of Safeguard facilities

Covered emissions, baseline, credits and net position of each facility
under the Safeguard Mechanism, for one financial year.

## Usage

``` r
cer_safeguard_facilities(year = NULL)
```

## Source

Clean Energy Regulator, Safeguard data,
<https://cer.gov.au/markets/reports-and-data/safeguard-data>. Licensed
under CC BY 4.0. The mechanism is set up by the *National Greenhouse and
Energy Reporting Act 2007* and the *National Greenhouse and Energy
Reporting (Safeguard Mechanism) Rule 2015*.

## Arguments

- year:

  A financial year, as the year it ends in (`2025`) or as text
  (`"2024-25"`), from 2016-17. `NULL`, the default, gives the newest.

## Value

A
[cer_tbl](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)
with one row per facility. If the operator changed during the year there
is a row for each. Amounts are tonnes of carbon dioxide equivalent, or
units (one unit is one tonne).

- `facility_name`, `responsible_emitter`, `responsible_emitter_abn_acn`
  (to 2022-23), `state_territory_of_operation`, `anzsic` (industry, from
  2023-24);

- `type_of_baseline`: to 2022-23, in that year's own words;

- `erc`: the emissions reduction contribution, the factor by which the
  baseline has been scaled down, from 2023-24;

- `baseline_emissions_number`, `covered_emissions`,
  `borrowing_adjustment_amount`;

- `accus_issued`, `accus_deemed_surrendered`, `accus_surrendered`,
  `smcs_surrendered`;

- `net_emissions_number`: covered emissions plus ACCUs issued, less
  units surrendered or deemed surrendered;

- `net_position_number`: net emissions less the baseline, so a facility
  above its baseline has a positive number;

- `smcs_issued`, `units_relinquished`;

- `mymp_baseline_number`, `cumulative_mymp_net_emissions_number`,
  `cumulative_mymp_net_position_number`, `mymp_start_date`,
  `mymp_end_date`: for multi-year monitoring periods;

- `excess_emissions_start_date`, `excess_emissions_end_date`: to
  2022-23. The Regulator now publishes these in a separate table;

- `ghg_carbon_dioxide`, `ghg_methane`, `ghg_nitrous_oxide`, `ghg_other`:
  covered emissions by gas, from 2023-24;

- `notes`, `financial_year`;

- `regime`: `"pre_reform"` or `"post_reform"`;

- `eligible_only`: `TRUE` for a facility that is listed only because it
  can earn SMCs (section 58B of the Rule), which the Regulator says in
  `notes`;

- `teba_declared`: whether the facility is in
  [`cer_safeguard_teba_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_teba_facilities.md)
  for that year.

## Comparing years

Every year has the same columns, so years can be stacked with
[`rbind()`](https://rdrr.io/r/base/cbind.html). Columns the Regulator
did not publish that year are missing throughout. The mechanism was
reformed on 1 July 2023, and `regime` says which side of that a year is
on. Baselines before and after are not comparable: they were set in
different ways, and only the newer ones fall each year. Safeguard
Mechanism Credits (SMCs) did not exist before.

## Adding up covered emissions

From 2023-24 the table also lists facilities that are not covered that
year but can still earn SMCs. The Regulator leaves them out of its own
totals. Keep the rows where `eligible_only` is `FALSE` to do the same.
In 2024-25 that gives its 208 facilities and 132.8 million tonnes; all
rows give 133.9.

## Multi-year monitoring periods

A facility in such a period is held to its baseline over several years
together. In 2017-18 to 2022-23 the Regulator gave no baseline or net
emissions for the single year in that case, so both are missing.

## See also

Other safeguard:
[`cer_safeguard_baseline_trajectory()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_baseline_trajectory.md),
[`cer_safeguard_industry_baselines()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_industry_baselines.md),
[`cer_safeguard_teba_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_teba_facilities.md)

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
