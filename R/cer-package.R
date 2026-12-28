#' cer: data from the Australian Clean Energy Regulator
#'
#' Downloads files that the Regulator publishes and returns data frames with
#' numbers as numbers and dates as dates. No account or key is needed.
#'
#' * Large emitters under the Safeguard Mechanism: [cer_safeguard_facilities()],
#'   with the Mechanism's own rules in [cer_safeguard_industry_baselines()] and
#'   [cer_safeguard_baseline_trajectory()].
#' * Companies and power stations: [cer_nger_corporate()] and
#'   [cer_nger_electricity()].
#' * Australian carbon credit units (ACCUs): [cer_accu_projects()] and
#'   [cer_accu_methods()].
#' * Rooftop solar, batteries and water heaters: [cer_sres_installations()].
#'
#' Every table prints with the address of its source and the date it was
#' downloaded. Downloads are saved and used again for a day: see
#' [cer_clear_cache()].
#'
#' The data are published at <https://cer.gov.au/markets/reports-and-data> under
#' a Creative Commons Attribution 4.0 licence. The package is not connected with
#' the Regulator.
#'
#' @keywords internal
"_PACKAGE"

# cli's cli_abort(), cli_warn() and cli_inform() call rlang, which cli only suggests
#' @importFrom rlang abort
NULL
