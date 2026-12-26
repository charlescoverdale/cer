# How the default Safeguard baseline falls

The baseline per unit of output for a product, using the default
emissions intensity and the default rate of decline in the Safeguard
Rule:

## Usage

``` r
cer_safeguard_baseline_trajectory(industry, from_year = 2023, to_year = 2030)
```

## Arguments

- industry:

  A product from
  [`cer_safeguard_industry_baselines()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_industry_baselines.md),
  ignoring case, or its section number in Schedule 1 as text, such as
  `"7"` for aluminium.

- from_year, to_year:

  The first and last financial year, as the year they **start** in:
  `2023` is 2023-24, the first year of the reformed mechanism.

## Value

A data frame with `year` (the year it starts in), `financial_year`,
`default_emissions_intensity`, `decline_factor` (\\ERC_t\\) and
`baseline`, in tonnes of carbon dioxide equivalent per unit of the
product.

## Details

\$\$b_t = EI \times ERC_t\$\$

\\EI\\ is the default (industry average) emissions intensity in
Schedule 1. \\ERC_t\\ is the default emissions reduction contribution in
section 31: 0.951 in 2023-24, falling by 0.049 a year to 0.657 in
2029-30, and by 0.03285 a year after that until it reaches zero.

## Which facilities this describes

Few facilities follow this path exactly before 2029-30.

- An existing facility moves from its own emissions intensity to the
  default one over the years to 2029-30 (sections 11 to 13), so its
  baseline is a mix of the two.

- A new facility, or an existing one making something new, uses the best
  practice intensity in Schedule 1, which is lower.

- A trade-exposed facility can have a slower decline: see
  [`cer_safeguard_teba_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_teba_facilities.md).

- A baseline that comes to less than 100,000 tonnes is raised to that,
  unless a borrowing adjustment is what brought it down (section 10).

## References

*National Greenhouse and Energy Reporting (Safeguard Mechanism) Rule
2015* (F2015L01637), compilation No. 13 of 31 August 2024, sections 31
to 33 and Schedule 1.
<https://www.legislation.gov.au/F2015L01637/latest/text>

## See also

Other safeguard:
[`cer_safeguard_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_facilities.md),
[`cer_safeguard_industry_baselines()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_industry_baselines.md),
[`cer_safeguard_teba_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_teba_facilities.md)

## Examples

``` r
cer_safeguard_baseline_trajectory("Aluminium")
cer_safeguard_baseline_trajectory("63", to_year = 2035)
```
