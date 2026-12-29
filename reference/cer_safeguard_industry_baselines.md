# Default emissions intensities in the Safeguard Rule

The default emissions intensity of each product in Schedule 1 of the
Safeguard Rule: how much the industry emits on average for one tonne, or
other unit, of what it makes. The Rule calls products "production
variables".

## Usage

``` r
cer_safeguard_industry_baselines()
```

## Source

*National Greenhouse and Energy Reporting (Safeguard Mechanism) Rule
2015*, <https://www.legislation.gov.au/F2015L01637/latest/text>. Based
on content from the Federal Register of Legislation, licensed under CC
BY 4.0. For the latest information on Australian Government legislation
go to <https://www.legislation.gov.au>.

## Value

A data frame (see
[`print.cer_tbl()`](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md))
with `section` (of Schedule 1, as text), `production_variable`,
`default_emissions_intensity`, `unit` (in the Rule's words, except that
section 57 on electricity is shortened) and `source`.

## Details

Eleven production variables are left out, because the Rule does not give
one number for them. For run-of-mine coal the default depends on the
mine's own emissions, and for petroleum refining on the fuel standards
the refinery meets. The rest, such as renewable diesel and rare earths,
have no default.

The table comes with the package. It was read from the compilation of
the Rule named in `source`. Later amendments can add products or change
values.

## See also

Other Safeguard Mechanism:
[`cer_safeguard_baseline_trajectory()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_baseline_trajectory.md),
[`cer_safeguard_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_facilities.md)

## Examples

``` r
b <- cer_safeguard_industry_baselines()
b[b$production_variable %in% c("Aluminium", "Alumina"), 1:4]
```
