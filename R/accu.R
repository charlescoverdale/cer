# ACCU Scheme: project register, contracts and relinquishments.

ACCU_PROJECT_CSV  <- "https://cer.gov.au/document/accu-scheme-project-register-0"
ACCU_CONTRACT_CSV <- "https://cer.gov.au/document/carbon-abatement-contract-register-0"

# The register with numbers and dates converted, and four columns added:
# `method_name`, `chubb_recommendation`, `status` and `accus_relinquished`.
accu_register <- function() {
  title <- "the ACCU Scheme project register"
  file <- cer_file(ACCU_PROJECT_CSV, title)
  df <- cer_read(file, header = "^Project ID$")
  need <- function(column) cer_need(df, column, "The ACCU Scheme project register")

  units <- grep("total_units_issued|units_issued_in_financial_year|units_relinquished", names(df), value = TRUE)
  for (column in c(units, "nominated_permanence_period_if_applicable")) {
    df[[column]] <- cer_number(need(column), column)
  }
  for (column in c("date_project_registered", "crediting_period_start_date", "crediting_period_end_date")) {
    df[[column]] <- cer_date(need(column))
  }

  method <- accu_method_match(need("method"), need("method_url"))
  df$method_name <- method$method
  df$chubb_recommendation <- method$chubb_recommendation
  revoked <- tolower(need("project_revoked")) %in% "yes"
  ended <- !is.na(df$crediting_period_end_date) & df$crediting_period_end_date < Sys.Date()
  df$status <- ifelse(revoked, "revoked", ifelse(ended, "completed", "active"))
  df$accus_relinquished <- need("total_number_of_kaccus_units_relinquished") +
    need("total_number_of_nkaccus_units_relinquished")
  list(df = df, file = file)
}

#' ACCU Scheme project register
#'
#' Every project in the Clean Energy Regulator's register of the Australian
#' Carbon Credit Unit (ACCU) Scheme, with its proponent, method, location,
#' crediting period and the ACCUs issued to it in each financial year.
#'
#' The Regulator updates the register about once a month and keeps no earlier
#' versions. The file is kept for a day and then downloaded again: see
#' [cer_clear_cache()].
#'
#' @param state Australian states to keep, as codes or names (`"NSW"`,
#'   `c("VIC", "Queensland")`). A project in several states is kept if any of
#'   them matches. The 44 or so projects listed as "Nation Wide" are only in
#'   the full register. `NULL` keeps everything.
#' @param method Text to look for in the method's title, ignoring case, such as
#'   `"savanna"` or `"landfill gas"`. Several are matched as "any of".
#' @param status `"all"` (the default), `"active"`, `"completed"` or
#'   `"revoked"`. The register marks revoked projects. This package calls the
#'   others completed once their crediting period has ended, and active before
#'   that.
#'
#' @return A [cer_tbl][print.cer_tbl] with one row per project. The columns are the register's
#'   own, in lower case with underscores, plus:
#'   * `method_name`: the method's name without its legal wrapping;
#'   * `chubb_recommendation`: the number of the recommendation that the
#'     Independent Review of ACCUs made about the method, if it made one (see
#'     [cer_method_integrity()]);
#'   * `status`: see above;
#'   * `accus_relinquished`: ACCUs handed back, adding the two columns the
#'     register gives for Kyoto and non-Kyoto units.
#'
#'   Issued ACCUs are in `accus_total_units_issued`.
#'
#' @source Clean Energy Regulator, ACCU project and contract register,
#'   <https://cer.gov.au/markets/reports-and-data/accu-project-and-contract-register>.
#'   Licensed under CC BY 4.0. The scheme is set up by the *Carbon Credits
#'   (Carbon Farming Initiative) Act 2011*.
#'
#' @family accu
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try({
#'   nt <- cer_accu_projects(state = "NT", method = "savanna")
#'   sum(nt$accus_total_units_issued)
#' })
#' options(op)
#' }
cer_accu_projects <- function(state = NULL, method = NULL,
                               status = c("all", "active", "completed", "revoked")) {
  state <- cer_state_code(state)
  status <- match.arg(status)
  reg <- accu_register()
  df <- reg$df
  keep <- cer_contains(df$method, method, "method") &
    cer_contains(cer_need(df, "project_location", "The ACCU Scheme project register"),
                 if (!is.null(state)) unname(CER_STATES[state]), "state")
  if (status != "all") keep <- keep & df$status == status
  new_cer_tbl(df[keep, , drop = FALSE], reg$file, "ACCU Scheme project register")
}

#' ACCUs issued to each project
#'
#' The project register cut down to who has been issued what: ACCUs issued,
#' handed back, and the difference.
#'
#' `from` and `to` choose projects by their crediting period, not ACCUs by the
#' date they were issued. For ACCUs issued in one year, use the
#' `units_issued_in_financial_year` columns of [cer_accu_projects()].
#'
#' @param method Text to look for in the method's title, ignoring case.
#' @param project_id Project identifiers, such as `"ERF101930"`.
#' @param from,to Dates. Projects whose crediting period overlaps the time
#'   between them are kept.
#'
#' @return A [cer_tbl][print.cer_tbl] with one row per project: `project_id`, `project_name`,
#'   `project_proponent`, `method_name`, `method_type`, `project_location`,
#'   `status`, `crediting_period_start_date`, `crediting_period_end_date`,
#'   `accus_total_units_issued`, `accus_relinquished` and `accus_net`.
#' @source Clean Energy Regulator, ACCU project and contract register,
#'   <https://cer.gov.au/markets/reports-and-data/accu-project-and-contract-register>.
#'   Licensed under CC BY 4.0.
#' @family accu
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try(head(cer_accu_issuances(method = "savanna")))
#' options(op)
#' }
cer_accu_issuances <- function(method = NULL, project_id = NULL,
                                from = NULL, to = NULL) {
  from <- cer_as_date(from, "from")
  to <- cer_as_date(to, "to")
  if (!is.null(from) && !is.null(to) && from > to) {
    cli::cli_abort("{.arg from} ({from}) is after {.arg to} ({to}).", call = NULL)
  }
  reg <- accu_register()
  df <- reg$df
  keep <- cer_contains(df$method, method, "method") & accu_ids(df$project_id, project_id)
  if (!is.null(from)) keep <- keep & (is.na(df$crediting_period_end_date) | df$crediting_period_end_date >= from)
  if (!is.null(to)) keep <- keep & !is.na(df$crediting_period_start_date) & df$crediting_period_start_date <= to
  df$accus_net <- df$accus_total_units_issued - df$accus_relinquished
  cols <- c("project_id", "project_name", "project_proponent", "method_name", "method_type",
            "project_location", "status", "crediting_period_start_date", "crediting_period_end_date",
            "accus_total_units_issued", "accus_relinquished", "accus_net")
  new_cer_tbl(df[keep, cols, drop = FALSE], reg$file, "ACCUs issued by project")
}

# TRUE for the rows with one of the ids. An id that is not there is reported.
accu_ids <- function(x, ids) {
  if (is.null(ids)) return(rep(TRUE, length(x)))
  ids <- toupper(trimws(as.character(ids)))
  gone <- setdiff(ids, toupper(x))
  if (length(gone) > 0L) cli::cli_warn("Not in the project register: {.val {gone}}.")
  toupper(x) %in% ids
}

#' ACCUs handed back by each project
#'
#' Projects that have relinquished ACCUs, for example after a reversal of
#' stored carbon or because too many were issued.
#'
#' @param project_id Project identifiers, or `NULL` for every project.
#'
#' @return The same columns as [cer_accu_issuances()], for projects with
#'   `accus_relinquished` above zero.
#' @source Clean Energy Regulator, ACCU project and contract register,
#'   <https://cer.gov.au/markets/reports-and-data/accu-project-and-contract-register>.
#'   Licensed under CC BY 4.0.
#' @family accu
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try(cer_accu_relinquishments())
#' options(op)
#' }
cer_accu_relinquishments <- function(project_id = NULL) {
  df <- cer_accu_issuances(project_id = project_id)
  attr(df, "cer_title") <- "ACCUs relinquished by project"
  df[df$accus_relinquished > 0, , drop = FALSE]
}

#' Carbon abatement contract register
#'
#' The Commonwealth's contracts to buy ACCUs, from the auctions held since
#' April 2015.
#'
#' @param auction Auctions to keep, by the month they were held: `"2023-03"`,
#'   `"Mar-23"` or `"March 2023"`. The register gives no auction numbers.
#'   `NULL` keeps everything.
#'
#' @return A [cer_tbl][print.cer_tbl] with one row per contract. Volumes are in ACCUs and
#'   periods in years. `auction_date` is the first of the month, since the
#'   register gives only the month.
#' @source Clean Energy Regulator, ACCU project and contract register,
#'   <https://cer.gov.au/markets/reports-and-data/accu-project-and-contract-register>.
#'   Licensed under CC BY 4.0.
#' @family accu
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try({
#'   k <- cer_accu_contracts(auction = "2023-03")
#'   sum(k$original_volume_of_abatement_committed_under_contract)
#' })
#' options(op)
#' }
cer_accu_contracts <- function(auction = NULL) {
  months <- accu_auction_months(auction)
  title <- "the carbon abatement contract register"
  file <- cer_file(ACCU_CONTRACT_CSV, title)
  df <- cer_read(file, header = "Contract ID$")
  for (column in grep("volume|years|contract_length|actual_contract_duration", names(df), value = TRUE)) {
    df[[column]] <- cer_number(df[[column]], column)
  }
  df$actual_contract_end_date <- cer_date(cer_need(df, "actual_contract_end_date", "The contract register"))
  df$auction_date <- cer_month(cer_need(df, "auction_date", "The contract register"))
  if (!is.null(months)) {
    gone <- months[!months %in% df$auction_date]
    if (length(gone) > 0L) {
      held <- format(sort(unique(df$auction_date)), "%Y-%m")
      cli::cli_warn(c("No auction was held in {.val {format(gone, '%Y-%m')}}.",
                      "i" = "The register has {.val {held}}."))
    }
    df <- df[df$auction_date %in% months, , drop = FALSE]
  }
  new_cer_tbl(df, file, "Carbon abatement contract register")
}

accu_auction_months <- function(auction) {
  if (is.null(auction)) return(NULL)
  x <- trimws(as.character(auction))
  out <- cer_month(x)
  iso <- grepl("^[0-9]{4}-(0[1-9]|1[0-2])(-[0-9]{2})?$", x)
  if (any(iso)) out[iso] <- as.Date(paste0(substr(x[iso], 1L, 7L), "-01"))
  if (length(out) == 0L || anyNA(out)) {
    cli::cli_abort(c("{.arg auction} must be the month of an auction, such as {.val 2023-03}.",
                     "x" = "Not a month: {.val {x[is.na(out)]}}."), call = NULL)
  }
  out
}
