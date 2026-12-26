#' Functions that have been removed
#'
#' These stop with an explanation.
#'
#' * `cer_nger_climate_active()` renamed columns and marked the result as ready
#'   for Climate Active. The names were this package's own, not a Climate Active
#'   format, and no NGER table had the columns it looked for, so it renamed
#'   nothing. Use [cer_nger_scope()].
#' * `cer_international_comparator()` gave one rounded price for each of six
#'   carbon markets, with no date or exact source. For prices with sources, use
#'   the carbondata package.
#'
#' @param ... Ignored.
#' @return Nothing. They always stop.
#' @name cer-defunct
#' @keywords internal
NULL

#' @rdname cer-defunct
#' @export
cer_nger_climate_active <- function(...) {
  cli::cli_abort(c(
    "{.fn cer_nger_climate_active} has been removed.",
    "i" = "It renamed columns to names that no Climate Active form uses, and did not work on any NGER table.",
    "i" = "Use {.fn cer_nger_scope} to choose a scope of emissions."
  ), call = NULL)
}

#' @rdname cer-defunct
#' @export
cer_international_comparator <- function(...) {
  cli::cli_abort(c(
    "{.fn cer_international_comparator} has been removed.",
    "i" = "Its prices were rounded and had no date or exact source.",
    "i" = "The {.pkg carbondata} package has carbon prices with their sources: {.url https://github.com/charlescoverdale/carbondata}."
  ), call = NULL)
}
