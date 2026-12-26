# Quarterly Carbon Market Report (QCMR) workbooks.

QCMR_PAGE <- paste0(CER_REPORTS, "/quarterly-carbon-market-reports")
QCMR_MONTHS <- c("march", "june", "september", "december")

#' Data behind the Quarterly Carbon Market Report
#'
#' The Regulator's quarterly report on Australia's carbon and renewable energy
#' markets comes with a workbook that holds the numbers behind its figures. This
#' reads one figure, or the list of figures.
#'
#' Figure numbers change from one report to the next. Find a figure by its title
#' in the list, not by a number used before.
#'
#' @param quarter `"latest"` (the default), or a quarter such as `"2025q4"` or
#'   `"2025-Q4"`. Workbooks begin with the December quarter of 2023. Earlier
#'   reports are PDFs only, but the figures in a workbook go back many years.
#' @param sheet `"Contents"` (the default) for the list of figures, or a figure:
#'   `"Figure 1.1"` or `"1.1"`.
#'
#' @return A [cer_tbl][print.cer_tbl]. The list of figures has `figure`, `title`
#'   and `section`. A figure has the columns of its sheet, usually `year` and
#'   `quarter` and then one for each category, in lower case with underscores.
#'   The text printed under a table is in the attribute `"notes"`.
#'
#'   Small numbers that the Regulator gives only as, say, "<0.1" are missing, and
#'   a warning says how many there are. Some figures are only a picture, mostly
#'   those of prices, because the Regulator may not publish the numbers. These
#'   stop with an error that says so.
#'
#' @source Clean Energy Regulator, Quarterly Carbon Market Reports,
#'   <https://cer.gov.au/markets/reports-and-data/quarterly-carbon-market-reports>.
#'   Licensed under CC BY 4.0.
#' @family qcmr
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try({
#'   figures <- cer_qcmr("2025q4")
#'   figures[grepl("holdings", figures$title), ]
#'   cer_qcmr("2025q4", "Figure 1.1")
#' })
#' options(op)
#' }
cer_qcmr <- function(quarter = "latest", sheet = "Contents") {
  file <- qcmr_file(quarter)
  sheets <- readxl::excel_sheets(file$path)
  sheet <- qcmr_sheet(sheet, sheets)
  raw <- as.data.frame(suppressMessages(readxl::read_excel(
    file$path, sheet = sheet, col_names = FALSE, col_types = "text", .name_repair = "minimal"
  )))
  if (trimws(tolower(sheet)) == "contents") {
    out <- qcmr_contents(raw)
    return(new_cer_tbl(out, file, paste("Figures in the", file$title)))
  }
  got <- qcmr_table(raw, trimws(sheet))
  out <- new_cer_tbl(got$table, file, paste0(file$title, ", ", got$title))
  attr(out, "notes") <- got$notes
  out
}

# "2025q4", "2025-Q4" or "2025 Q4" to a year and a month.
qcmr_quarter <- function(quarter) {
  ok <- is.character(quarter) && length(quarter) == 1L && !is.na(quarter)
  part <- if (ok) regmatches(quarter, regexec("^ *([0-9]{4})[- ]?[qQ]([1-4]) *$", quarter))[[1L]]
  if (length(part) != 3L) {
    cli::cli_abort("{.arg quarter} must be {.val latest} or a quarter such as {.val 2025q4}.", call = NULL)
  }
  list(year = as.integer(part[2L]), month = QCMR_MONTHS[as.integer(part[3L])])
}

qcmr_month <- function(month) paste0(toupper(substr(month, 1L, 1L)), substring(month, 2L))

qcmr_file <- function(quarter) {
  latest <- identical(quarter, "latest")
  if (!latest) want <- qcmr_quarter(quarter)
  index <- cer_page(QCMR_PAGE)
  if (index$status != "ok") {
    cli::cli_abort(c("Could not look up the Quarterly Carbon Market Reports.", "x" = "{index$reason}"),
                   class = c("cer_failed", "cer_download_error"), call = NULL)
  }
  reports <- qcmr_reports(index$html)
  if (nrow(reports) == 0L) {
    cli::cli_abort(c("Could not find the reports on the CER's website, which may have changed.",
                     "i" = "Look at {.url {QCMR_PAGE}}.",
                     "i" = "If they are there, please report it at {.url https://github.com/charlescoverdale/cer/issues}."),
                   class = c("cer_missing", "cer_download_error"), call = NULL)
  }
  # A report's page can go up before its workbook, so "latest" also tries the
  # quarter before.
  try_these <- if (latest) utils::head(reports, 2L) else
    reports[reports$year == want$year & reports$month == want$month, , drop = FALSE]
  for (i in seq_len(nrow(try_these))) {
    link <- cer_find_document(try_these$url[i], "^qcmr-data-workbook-", "the workbook")
    if (length(link) > 0L) {
      return(cer_file(link[1L], sprintf("Quarterly Carbon Market Report workbook, %s quarter %d",
                                        qcmr_month(try_these$month[i]), try_these$year[i])))
    }
  }
  cli::cli_abort(c(
    if (latest) "The CER has no workbook for its latest reports." else
      "The CER has no workbook for the {qcmr_month(want$month)} quarter of {want$year}.",
    "i" = "They begin with the December quarter of 2023 ({.val 2023q4}).",
    "i" = "The newest report is for the {qcmr_month(reports$month[1L])} quarter of {reports$year[1L]}."
  ), class = c("cer_missing", "cer_download_error"), call = NULL)
}

# The page of each quarter's report, newest first.
qcmr_reports <- function(html) {
  found <- regmatches(html, gregexpr("href=\"[^\"#?]*/quarterly-carbon-market-report-[a-z]+-quarter-20[0-9]{2}/?\"", html))[[1L]]
  found <- unique(sub("/$", "", gsub("^href=\"|\"$", "", found)))
  found <- found[!grepl("/document/", found, fixed = TRUE)]
  part <- regmatches(found, regexec("report-([a-z]+)-quarter-(20[0-9]{2})$", found))
  out <- data.frame(url = ifelse(startsWith(found, "/"), paste0(CER_BASE_URL, found), found),
                    year = as.integer(vapply(part, `[`, "", 3L)), month = vapply(part, `[`, "", 2L))
  out <- out[out$month %in% QCMR_MONTHS, , drop = FALSE]
  out <- out[order(-out$year, -match(out$month, QCMR_MONTHS)), , drop = FALSE]
  rownames(out) <- NULL
  out
}

qcmr_sheet <- function(sheet, sheets) {
  if (!is.character(sheet) || length(sheet) != 1L || is.na(sheet)) {
    cli::cli_abort("{.arg sheet} must be {.val Contents} or one figure, such as {.val Figure 1.1}.", call = NULL)
  }
  # The other sheets, such as the disclaimer, are text.
  sheets <- sheets[grepl("^ *(contents|figure .*) *$", sheets, ignore.case = TRUE)]
  plain <- function(x) sub("^figure *", "", trimws(tolower(x)))
  hit <- which(plain(sheets) == plain(sheet))
  if (length(hit) != 1L) {
    cli::cli_abort(c("The workbook has no sheet {.val {sheet}}.",
                     "i" = "It has {.val {trimws(sheets)}}."), call = NULL)
  }
  sheets[hit]
}

qcmr_contents <- function(raw) {
  number <- trimws(raw[[1L]])
  title <- if (ncol(raw) > 1L) trimws(raw[[2L]]) else rep(NA_character_, nrow(raw))
  is_figure <- !is.na(number) & grepl("^Figure +[A-Z0-9]+\\.[0-9]+$", number) & !is.na(title)
  heading <- is.na(number) & !is.na(title)
  last <- cummax(ifelse(heading, seq_along(title), 0L))
  section <- ifelse(last > 0L, title[pmax(last, 1L)], NA_character_)
  if (!any(is_figure)) {
    cli::cli_abort(c("The layout of the list of figures has changed, and this version of cer cannot read it.",
                     "i" = "Please report it at {.url https://github.com/charlescoverdale/cer/issues}."),
                   class = "cer_layout_error", call = NULL)
  }
  data.frame(figure = number, title = title, section = section)[is_figure, , drop = FALSE]
}

# A figure's sheet has a title, a date, the table, and then notes in the first
# column. The table starts at the first row with two filled cells and ends at
# the first row with fewer.
qcmr_table <- function(raw, name) {
  raw[] <- lapply(raw, function(x) { x <- trimws(x); x[!is.na(x) & !nzchar(x)] <- NA; x })
  filled <- rowSums(!is.na(raw))
  first <- raw[[1L]]
  title <- first[!is.na(first) & grepl("^Figure ", first)][1L]
  title <- if (is.na(title)) name else title
  head <- which(filled >= 2L)[1L]
  if (is.na(head)) {
    cli::cli_abort(c("{name} is only a picture in this workbook, so there are no numbers to read.",
                     "i" = "{title}"), class = c("cer_missing", "cer_download_error"), call = NULL)
  }
  after <- which(filled < 2L & seq_along(filled) > head)
  end <- if (length(after) > 0L) after[1L] - 1L else nrow(raw)
  columns <- !is.na(unlist(raw[head, ], use.names = FALSE))
  body <- seq_len(nrow(raw)) > head & seq_len(nrow(raw)) <= end
  table <- raw[body, columns, drop = FALSE]
  names(table) <- cer_clean_names(unlist(raw[head, columns], use.names = FALSE))

  # A row under a table of years that is not a year is a remark or a total.
  if (names(table)[1L] %in% c("year", "financial_year")) {
    extra <- !grepl("^20[0-9]{2}([^0-9]|$)", table[[1L]])
    remark <- apply(table[extra, , drop = FALSE], 1L, function(x) paste(x[!is.na(x)], collapse = "; "))
    table <- table[!extra, , drop = FALSE]
  } else {
    remark <- character(0)
  }
  # Months are written once and the cell covers the weeks below.
  if (names(table)[1L] == "month" && nrow(table) > 0L) {
    table$month <- table$month[cummax(ifelse(is.na(table$month), 0L, seq_along(table$month)))]
  }
  small <- 0L
  number <- "^-?[0-9]+(\\.[0-9]+)?([eE][-+]?[0-9]+)?$"
  table[] <- lapply(table, function(x) {
    x <- cer_missing(x)
    less <- !is.na(x) & grepl("^<", x)
    rest <- x[!is.na(x) & !less]
    if (length(rest) == 0L && !any(less)) return(as.numeric(x))
    if (length(rest) > 0L && !all(grepl(number, rest))) return(x)
    small <<- small + sum(less)
    x[less] <- NA
    as.numeric(x)
  })
  if (small > 0L) {
    cli::cli_warn("{name}: {small} value{?s} that the CER gives only as {.val <0.1} or similar {?is/are} missing.")
  }
  rownames(table) <- NULL
  list(table = table, title = title, notes = c(unname(remark), first[!is.na(first) & seq_along(first) > end]))
}
