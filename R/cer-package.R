#' cer: data from the Australian Clean Energy Regulator
#'
#' Downloads the Regulator's registers and yearly files, and returns data frames
#' with numbers as numbers and dates as dates. No account or key is needed.
#'
#' * Australian carbon credit units (ACCUs): [cer_accu_projects()],
#'   [cer_accu_issuances()], [cer_accu_contracts()],
#'   [cer_accu_relinquishments()], [cer_accu_methods()].
#' * The Safeguard Mechanism: [cer_safeguard_facilities()],
#'   [cer_safeguard_baseline_trajectory()],
#'   [cer_safeguard_industry_baselines()], [cer_safeguard_teba_facilities()].
#' * National Greenhouse and Energy Reporting (NGER): [cer_nger_corporate()],
#'   [cer_nger_electricity()], [cer_nger_scope()].
#' * The Renewable Energy Target: [cer_lgc_power_stations()],
#'   [cer_sres_installations()].
#' * The Quarterly Carbon Market Report: [cer_qcmr()], and
#'   [cer_reconcile()] to check your totals against it.
#'
#' Every table prints with the address of the file it came from, when it was
#' downloaded and its SHA-256 digest. [cer_manifest()] lists the files used in a
#' session and [cer_cite()] gives a citation for one.
#'
#' Downloads are kept for a day in the folder that [cer_cache_info()] shows. The
#' options `cer.cache_ttl` (in hours) and `cer.cache_dir` change that.
#'
#' The data are published at <https://cer.gov.au/markets/reports-and-data> under
#' a Creative Commons Attribution 4.0 licence. The package is not connected with
#' the Regulator.
#'
#' @keywords internal
"_PACKAGE"
