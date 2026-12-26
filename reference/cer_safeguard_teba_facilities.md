# Trade-exposed facilities with a slower decline

Facilities with a trade-exposed baseline-adjusted (TEBA) determination,
which makes their baseline fall more slowly than the default for the
financial years it covers.

## Usage

``` r
cer_safeguard_teba_facilities()
```

## Source

Clean Energy Regulator, Trade-exposed baseline-adjusted facility data,
<https://cer.gov.au/markets/reports-and-data/safeguard-data/trade-exposed-baseline-adjusted-facility-data>.
Licensed under CC BY 4.0.

## Value

A
[cer_tbl](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)
with one row per determination. If one was revoked and replaced, the
facility has two rows. Columns: `facility_name`, `responsible_emitter`,
`start_date` and `end_date` (the financial years covered),
`facility_type`, `decline_rate`, `erc_2023_24` to `erc_2026_27` (the
emissions reduction contribution, missing for years not covered),
`status` (`"current"` or `"historical"`) and `historical_reason`.

## Details

The table comes with the package. It was read from the Regulator's
website on the date shown when it is printed, and later determinations
are not in it.

## See also

Other safeguard:
[`cer_safeguard_baseline_trajectory()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_baseline_trajectory.md),
[`cer_safeguard_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_facilities.md),
[`cer_safeguard_industry_baselines()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_industry_baselines.md)

## Examples

``` r
teba <- cer_safeguard_teba_facilities()
teba[teba$status == "current", c("facility_name", "decline_rate", "erc_2024_25")]
```
