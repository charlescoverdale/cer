# cer: data from the Australian Clean Energy Regulator

Downloads files that the Regulator publishes and returns data frames
with numbers as numbers and dates as dates. No account or key is needed.

## Details

- Large emitters under the Safeguard Mechanism:
  [`cer_safeguard_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_facilities.md),
  with the Mechanism's own rules in
  [`cer_safeguard_industry_baselines()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_industry_baselines.md)
  and
  [`cer_safeguard_baseline_trajectory()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_baseline_trajectory.md).

- Companies and power stations:
  [`cer_nger_corporate()`](https://charlescoverdale.github.io/cer/reference/cer_nger_corporate.md)
  and
  [`cer_nger_electricity()`](https://charlescoverdale.github.io/cer/reference/cer_nger_electricity.md).

- Australian carbon credit units (ACCUs):
  [`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md)
  and
  [`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md).

- Rooftop solar, batteries and water heaters:
  [`cer_sres_installations()`](https://charlescoverdale.github.io/cer/reference/cer_sres_installations.md).

Every table prints with the address of its source and the date it was
downloaded. Downloads are saved and used again for a day: see
[`cer_clear_cache()`](https://charlescoverdale.github.io/cer/reference/cer_clear_cache.md).

The data are published at <https://cer.gov.au/markets/reports-and-data>
under a Creative Commons Attribution 4.0 licence. The package is not
connected with the Regulator.

## See also

Useful links:

- <https://charlescoverdale.github.io/cer/>

- <https://github.com/charlescoverdale/cer>

- Report bugs at <https://github.com/charlescoverdale/cer/issues>

## Author

**Maintainer**: Charles Coverdale <charlesfcoverdale@gmail.com>
([ORCID](https://orcid.org/0009-0005-0405-6153))

Authors:

- Charles Coverdale <charlesfcoverdale@gmail.com>
  ([ORCID](https://orcid.org/0009-0005-0405-6153))
