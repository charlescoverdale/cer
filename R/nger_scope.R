# Choosing a scope from NGER tables.

#' Choose a scope of emissions
#'
#' Adds one column, `emissions_t_co2e`, with the scope you ask for, and says in
#' the table which scope it is. This is to avoid adding up the wrong one.
#'
#' * **Scope 1** is what a company or facility emits itself.
#' * **Scope 2** is what was emitted to make the electricity, heat or steam it
#'   bought. The *location-based* figure uses the average for the state's grid,
#'   and every reporter has to give it. The *market-based* figure takes account
#'   of contracts and certificates for renewable electricity. It is voluntary,
#'   has been published since 2023-24, and few companies give it.
#'
#' @section Market-based figures:
#' These are in a file of their own, which is downloaded and matched on
#' the company's number. Companies that did not report one are missing, not
#' zero. A company may have used the method for only some of its facilities.
#' `market_based_coverage` gives the Regulator's note on that, so check it before
#' comparing the two methods.
#'
#' @param x A table from [cer_nger_corporate()] or [cer_nger_electricity()].
#' @param scope `"1_plus_2"` (the default, with location-based scope 2), `"1"`,
#'   `"2_location"` or `"2_market"`. The last is for companies only.
#' @param col_pattern For a table from elsewhere: a regular expression that
#'   matches the name of the one column to use. Say what it holds with `scope`,
#'   or the `scope` column will be missing.
#'
#' @return `x` as a data frame, with `emissions_t_co2e` (tonnes of carbon dioxide
#'   equivalent), `scope` and `scope_source_column` added, and
#'   `market_based_coverage` for `"2_market"`.
#' @source Clean Energy Regulator, NGER reporting data and registers,
#'   <https://cer.gov.au/markets/reports-and-data/nger-reporting-data-and-registers>.
#' @family nger
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try({
#'   x <- cer_nger_corporate(2025)
#'   sum(cer_nger_scope(x, "1")$emissions_t_co2e)
#'   market <- cer_nger_scope(x, "2_market")
#'   sum(!is.na(market$emissions_t_co2e))
#' })
#' options(op)
#' }
cer_nger_scope <- function(x, scope = c("1_plus_2", "1", "2_location", "2_market"), col_pattern = NULL) {
  scope_given <- !missing(scope)
  scope <- match.arg(scope)
  if (!is.data.frame(x)) {
    cli::cli_abort("{.arg x} must be a table from {.fn cer_nger_corporate} or {.fn cer_nger_electricity}.", call = NULL)
  }
  df <- as.data.frame(x)
  class(df) <- "data.frame"
  one <- "total_scope_1_emissions_t_co2_e"
  two <- "total_scope_2_emissions_t_co2_e"
  if (!is.null(col_pattern)) {
    used <- grep(col_pattern, names(df), value = TRUE, ignore.case = TRUE)
    if (length(used) != 1L) {
      cli::cli_abort(c("{.arg col_pattern} must match one column of {.arg x}, not {length(used)}.",
                       "i" = "The columns are {.val {names(df)}}."), call = NULL)
    }
    value <- df[[used]]
  } else if (scope == "2_market") {
    market <- nger_market(df)
    df$market_based_coverage <- market$coverage
    value <- market$emissions
    used <- "total_market_based_scope_2_emissions_t_co2_e"
  } else {
    used <- switch(scope, "1" = one, "2_location" = two, "1_plus_2" = c(one, two))
    if (!all(used %in% names(df))) {
      cli::cli_abort(c("{.arg x} has no column {.val {setdiff(used, names(df))}}.",
                       "i" = "For a table that is not from this package, use {.arg col_pattern}."), call = NULL)
    }
    value <- Reduce(`+`, df[used])
  }
  if (!is.numeric(value)) {
    cli::cli_abort("Column {.val {used}} does not hold numbers.", call = NULL)
  }
  df$emissions_t_co2e <- value
  df$scope <- rep(if (is.null(col_pattern) || scope_given) scope else NA_character_, nrow(df))
  df$scope_source_column <- rep(paste(used, collapse = " + "), nrow(df))
  df
}

# The market-based figure for each company in `df`, from the CER's separate file.
nger_market <- function(df) {
  if (!all(c("organisation_name", "identifying_details", "financial_year") %in% names(df))) {
    cli::cli_abort("Market-based emissions are published for companies only. {.arg x} must be from {.fn cer_nger_corporate}.",
                   call = NULL)
  }
  out <- data.frame(emissions = rep(NA_real_, nrow(df)), coverage = rep(NA_character_, nrow(df)))
  for (fy in unique(df$financial_year)) {
    if (as.integer(substr(fy, 1L, 4L)) < 2023L) {
      cli::cli_abort("Market-based emissions have been published since 2023-24, so there are none for {fy}.", call = NULL)
    }
    title <- paste("NGER market-based scope 2 data,", fy)
    file <- yearly_file("market", fy)
    market <- cer_read(file, header = "^Organisation name$")
    figure <- cer_need(market, "total_market_based_scope_2_emissions_t_co2_e", title)
    # The heading of this column changes every year. It is the only other one.
    coverage <- setdiff(names(market), c("organisation_name", "identifying_details",
                                         "total_market_based_scope_2_emissions_t_co2_e"))
    here <- which(df$financial_year == fy)
    row <- match(df$identifying_details[here], nger_id(cer_need(market, "identifying_details", title)))
    lost <- setdiff(seq_len(nrow(market)), row)
    if (length(lost) > 0L && nrow(df[here, ]) > 300L) {
      cli::cli_warn("{length(lost)} compan{?y/ies} in {title} {?is/are} not in the main table: {.val {market$organisation_name[lost]}}.")
    }
    out$emissions[here] <- cer_number(figure, "market-based emissions")[row]
    if (length(coverage) == 1L) out$coverage[here] <- market[[coverage]][row]
  }
  out
}

# Company numbers are written with and without spaces.
nger_id <- function(x) gsub(" ", "", x, fixed = TRUE)
