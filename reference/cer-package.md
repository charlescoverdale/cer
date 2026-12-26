# cer: data from the Australian Clean Energy Regulator

Downloads the Regulator's registers and yearly files, and returns data
frames with numbers as numbers and dates as dates. No account or key is
needed.

## Details

- Australian carbon credit units (ACCUs):
  [`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md),
  [`cer_accu_issuances()`](https://charlescoverdale.github.io/cer/reference/cer_accu_issuances.md),
  [`cer_accu_contracts()`](https://charlescoverdale.github.io/cer/reference/cer_accu_contracts.md),
  [`cer_accu_relinquishments()`](https://charlescoverdale.github.io/cer/reference/cer_accu_relinquishments.md),
  [`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md).

- The Safeguard Mechanism:
  [`cer_safeguard_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_facilities.md),
  [`cer_safeguard_baseline_trajectory()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_baseline_trajectory.md),
  [`cer_safeguard_industry_baselines()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_industry_baselines.md),
  [`cer_safeguard_teba_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_teba_facilities.md).

- National Greenhouse and Energy Reporting (NGER):
  [`cer_nger_corporate()`](https://charlescoverdale.github.io/cer/reference/cer_nger_corporate.md),
  [`cer_nger_electricity()`](https://charlescoverdale.github.io/cer/reference/cer_nger_electricity.md),
  [`cer_nger_scope()`](https://charlescoverdale.github.io/cer/reference/cer_nger_scope.md).

- The Renewable Energy Target:
  [`cer_lgc_power_stations()`](https://charlescoverdale.github.io/cer/reference/cer_lgc_power_stations.md),
  [`cer_sres_installations()`](https://charlescoverdale.github.io/cer/reference/cer_sres_installations.md).

- The Quarterly Carbon Market Report:
  [`cer_qcmr()`](https://charlescoverdale.github.io/cer/reference/cer_qcmr.md),
  and
  [`cer_reconcile()`](https://charlescoverdale.github.io/cer/reference/cer_reconcile.md)
  to check your totals against it.

Every table prints with the address of the file it came from, when it
was downloaded and its SHA-256 digest.
[`cer_manifest()`](https://charlescoverdale.github.io/cer/reference/cer_manifest.md)
lists the files used in a session and
[`cer_cite()`](https://charlescoverdale.github.io/cer/reference/cer_cite.md)
gives a citation for one.

Downloads are kept for a day in the folder that
[`cer_cache_info()`](https://charlescoverdale.github.io/cer/reference/cer_cache_info.md)
shows. The options `cer.cache_ttl` (in hours) and `cer.cache_dir` change
that.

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
