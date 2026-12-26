# Comparing a total with the Regulator's own.

#' Headline totals from the Quarterly Carbon Market Report
#'
#' Ten series from the workbook behind the Regulator's quarterly report, for
#' checking totals that you have worked out from its detailed files. They come
#' with the package, so this works without a connection. The header says which
#' report they are from. For a newer one, use [cer_qcmr()].
#'
#' Each `cumulative` series is the sum of its quarters from the first one in the
#' workbook. The Regulator revises earlier quarters, and these are the figures
#' as they stood at the report named in the header.
#'
#' @param quarter Quarters to keep, such as `"2024-Q4"`. `NULL` (the default)
#'   keeps all of them.
#' @param measure Series to keep:
#'   * `accu_issuances`, `accu_cumulative_issuances`: Australian carbon credit
#'     units (ACCUs) issued;
#'   * `accu_projects_registered`, `accu_cumulative_projects_registered`:
#'     projects registered under the ACCU Scheme. Projects that have since been
#'     revoked are left out, so leave out those with the status `"revoked"` in
#'     [cer_accu_projects()] before you compare;
#'   * `safeguard_accu_surrenders`, `safeguard_smc_surrenders`: ACCUs and
#'     Safeguard Mechanism credit units (SMCs) surrendered by Safeguard
#'     facilities;
#'   * `lgc_validations`, `lgc_cumulative_validations`: large-scale generation
#'     certificates validated;
#'   * `sres_solar_installations`, `sres_cumulative_solar_installations`:
#'     small-scale rooftop solar systems installed.
#'
#' @return A [cer_tbl][print.cer_tbl] with `quarter`, `measure`, `value`,
#'   `unit`, `source` (the figure and its column) and `note`.
#' @source Clean Energy Regulator, Quarterly Carbon Market Reports,
#'   <https://cer.gov.au/markets/reports-and-data/quarterly-carbon-market-reports>.
#' @family reconciliation
#' @export
#' @examples
#' cer_qcmr_reference("2024-Q4")[, c("measure", "value", "unit")]
cer_qcmr_reference <- function(quarter = NULL, measure = NULL) {
  df <- bundled_read("qcmr_headline_totals.csv")
  df$value <- as.numeric(df$value)
  keep <- rep(TRUE, nrow(df))
  if (!is.null(quarter)) keep <- keep & df$quarter %in% reference_choice(quarter, df$quarter, "quarter")
  if (!is.null(measure)) keep <- keep & df$measure %in% reference_choice(measure, df$measure, "measure")
  bundled_tbl(df[keep, , drop = FALSE], "qcmr_headline_totals.csv")
}

reference_choice <- function(x, known, arg) {
  known <- sort(unique(known))
  if (arg == "quarter" && is.character(x)) x <- sub("^ *([0-9]{4})[- ]?[qQ]([1-4]) *$", "\\1-Q\\2", x)
  bad <- if (is.character(x) && length(x) > 0L) x[!x %in% known] else x
  if (length(bad) > 0L || length(x) == 0L) {
    cli::cli_abort(c(
      "There {cli::qty(length(bad))}{?is/are} no {arg}{?s} {.val {bad}} in the headline totals.",
      "i" = if (arg == "quarter") "They run from {.val {known[1L]}} to {.val {known[length(known)]}}." else
        "They are {.val {known}}."
    ), call = NULL)
  }
  x
}

#' Compare a total with the Regulator's headline total
#'
#' Checks a number of yours against [cer_qcmr_reference()] and warns if they are
#' far apart.
#'
#' Small differences are normal. The Regulator corrects its registers after a
#' report has come out, and a register downloaded today includes what has
#' happened since the quarter ended.
#'
#' @param value One number, or a data frame with a column to add up.
#' @param quarter One quarter, such as `"2024-Q4"`.
#' @param measure One of the series in [cer_qcmr_reference()].
#' @param sum_column The column to add up, if `value` is a data frame with more
#'   than one column of numbers.
#' @param warn_pct Warn if the difference is a larger share of the headline
#'   total than this. The default, 0.02, is 2 per cent.
#'
#' @return A data frame with one row: `measure`, `quarter`, `value`,
#'   `reference` (the headline total), `diff` (`value` less `reference`),
#'   `pct_diff` (`diff` as a share of `reference`, so 0.01 is 1 per cent, or
#'   missing if `reference` is zero), `unit` and `source`.
#' @family reconciliation
#' @export
#' @examples
#' cer_reconcile(158.4e6, "2024-Q4", "accu_cumulative_issuances")
#'
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try({
#'   # Everything issued up to today, so more than at the end of the quarter
#'   projects <- cer_accu_projects()
#'   cer_reconcile(projects, "2026-Q3", "accu_cumulative_issuances",
#'                 sum_column = "accus_total_units_issued", warn_pct = 0.1)
#' })
#' options(op)
#' }
cer_reconcile <- function(value, quarter, measure, sum_column = NULL, warn_pct = 0.02) {
  if (!is.numeric(warn_pct) || length(warn_pct) != 1L || is.na(warn_pct) || warn_pct < 0) {
    cli::cli_abort("{.arg warn_pct} must be a share of zero or more, such as 0.02.", call = NULL)
  }
  if (length(quarter) != 1L || length(measure) != 1L) {
    cli::cli_abort("Give one {.arg quarter} and one {.arg measure}.", call = NULL)
  }
  if (is.data.frame(value)) value <- reconcile_sum(value, sum_column)
  if (!is.numeric(value) || length(value) != 1L || !is.finite(value)) {
    cli::cli_abort("{.arg value} must be one number, or a data frame.", call = NULL)
  }
  reference <- as.data.frame(cer_qcmr_reference(quarter, measure))
  if (nrow(reference) != 1L) {
    has <- sort(cer_qcmr_reference(measure = measure)$quarter)
    cli::cli_abort(c("The CER gives no {.val {measure}} for {.val {quarter}}.",
                     "i" = "The series runs from {.val {has[1L]}} to {.val {has[length(has)]}}."), call = NULL)
  }
  diff <- value - reference$value
  share <- if (reference$value == 0) NA_real_ else diff / reference$value
  if (if (is.na(share)) diff != 0 else abs(share) > warn_pct) {
    show <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
    apart <- if (is.na(share)) "not zero" else paste0(format(abs(100 * share), digits = 2), "% ", if (diff > 0) "above" else "below")
    cli::cli_warn(c(
      "Your {.val {measure}} for {reference$quarter} is {apart}{if (is.na(share)) ', but the CER\\'s total is' else ' the CER\\'s total'}.",
      "i" = "Yours is {show(value)} and the CER's is {show(reference$value)}."
    ))
  }
  data.frame(measure = measure, quarter = reference$quarter, value = value, reference = reference$value,
             diff = diff, pct_diff = share, unit = reference$unit, source = reference$source)
}

reconcile_sum <- function(x, column) {
  numbers <- names(x)[vapply(x, is.numeric, NA)]
  if (is.null(column) && length(numbers) == 1L) column <- numbers
  if (!is.character(column) || length(column) != 1L || !column %in% numbers) {
    cli::cli_abort(c(
      if (length(numbers) == 0L) "{.arg value} has no column of numbers." else
        "{.arg sum_column} must be one of {.val {numbers}}."
    ), call = NULL)
  }
  if (nrow(x) == 0L) cli::cli_abort("{.arg value} has no rows to add up.", call = NULL)
  lost <- sum(is.na(x[[column]]))
  if (lost > 0L) cli::cli_inform(c("i" = "Left out {lost} missing value{?s} of {.field {column}}."))
  sum(x[[column]], na.rm = TRUE)
}
