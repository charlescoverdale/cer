# Headline totals from the Quarterly Carbon Market Report

Ten series from the workbook behind the Regulator's quarterly report,
for checking totals that you have worked out from its detailed files.
They come with the package, so this works without a connection. The
header says which report they are from. For a newer one, use
[`cer_qcmr()`](https://charlescoverdale.github.io/cer/reference/cer_qcmr.md).

## Usage

``` r
cer_qcmr_reference(quarter = NULL, measure = NULL)
```

## Source

Clean Energy Regulator, Quarterly Carbon Market Reports,
<https://cer.gov.au/markets/reports-and-data/quarterly-carbon-market-reports>.

## Arguments

- quarter:

  Quarters to keep, such as `"2024-Q4"`. `NULL` (the default) keeps all
  of them.

- measure:

  Series to keep:

  - `accu_issuances`, `accu_cumulative_issuances`: Australian carbon
    credit units (ACCUs) issued;

  - `accu_projects_registered`, `accu_cumulative_projects_registered`:
    projects registered under the ACCU Scheme. Projects that have since
    been revoked are left out, so leave out those with the status
    `"revoked"` in
    [`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md)
    before you compare;

  - `safeguard_accu_surrenders`, `safeguard_smc_surrenders`: ACCUs and
    Safeguard Mechanism credit units (SMCs) surrendered by Safeguard
    facilities;

  - `lgc_validations`, `lgc_cumulative_validations`: large-scale
    generation certificates validated;

  - `sres_solar_installations`, `sres_cumulative_solar_installations`:
    small-scale rooftop solar systems installed.

## Value

A
[cer_tbl](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)
with `quarter`, `measure`, `value`, `unit`, `source` (the figure and its
column) and `note`.

## Details

Each `cumulative` series is the sum of its quarters from the first one
in the workbook. The Regulator revises earlier quarters, and these are
the figures as they stood at the report named in the header.

## See also

Other reconciliation:
[`cer_reconcile()`](https://charlescoverdale.github.io/cer/reference/cer_reconcile.md)

## Examples

``` r
cer_qcmr_reference("2024-Q4")[, c("measure", "value", "unit")]
```
