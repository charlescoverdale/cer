# Small-scale Renewable Energy Scheme (SRES): installations by postcode.

SRES_XLSX <- c(
  installations = "https://cer.gov.au/document/sres-postcode-data-installations-2011-to-present-and-totals",
  capacity = "https://cer.gov.au/document/sres-postcode-data-capacity-2011-to-present-and-totals"
)
SRES_SHEET <- c(solar_pv = "SGU-Solar", swh = "SWH-Solar", heat_pump = "SWH-Air Source Heat Pump",
                battery = "SGU-Battery", wind = "SGU-Wind", hydro = "SGU-Hydro")

#' Rooftop solar, batteries and water heaters by postcode
#'
#' Small systems installed under the Small-scale Renewable Energy Scheme (SRES) in each
#' postcode and month since January 2011, as a number of systems or as capacity.
#'
#' @section What the figures count:
#' A system is counted once certificates have been created for it, which its owner has 12
#' months to do, so figures for this year and last year will go on rising. Upgrades and
#' replacements are counted too, and systems that are no longer in use are not taken off, so a
#' total is not the number of systems working today.
#'
#' @param technology One of `"solar_pv"` (solar panels, the default), `"swh"` (solar water
#'   heaters), `"heat_pump"` (air source heat pump water heaters), `"battery"` (from July 2025),
#'   `"wind"` or `"hydro"`.
#' @param postcode Postcodes to keep. They are text of four digits, and `800` is read as
#'   `"0800"`. `NULL` keeps all.
#' @param measure `"installations"` (the default) for the number of systems, or `"capacity"`.
#'   The Regulator gives no capacity for water heaters and heat pumps.
#' @param by `"month"` (the default), or `"total"` for one row per postcode.
#'
#' @return A data frame (see [print.cer_tbl()]). With `by = "month"` it has one row per
#'   postcode and month: `postcode`, `month` (its first day) and the figure. With
#'   `by = "total"` it has one row per postcode: `postcode`, `period_2001_2010` (which the
#'   Regulator only gives as a total) and the figure for all years.
#'
#'   The name of the figure says what it is: `installations`, `capacity_kw`, or for batteries
#'   `capacity_kwh`, the energy that they can store and give back. For wind and hydro, months
#'   with no installations anywhere in Australia are left out. A few systems are under postcode
#'   `"0000"`, which is not a real one.
#'
#' @source Clean Energy Regulator, Small-scale installation postcode data,
#'   <https://cer.gov.au/markets/reports-and-data/small-scale-installation-postcode-data>.
#'   Licensed under CC BY 4.0. The scheme is set up by the *Renewable Energy (Electricity) Act
#'   2000*.
#' @family rooftop solar and batteries
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try({
#'   solar <- cer_sres_installations("solar_pv", by = "total")
#'   head(solar[order(-solar$installations), ])
#'
#'   cer_sres_installations("battery", postcode = "2000", measure = "capacity")
#' })
#' options(op)
#' }
cer_sres_installations <- function(technology = c("solar_pv", "swh", "heat_pump", "battery", "wind", "hydro"),
                                   postcode = NULL,
                                   measure = c("installations", "capacity"),
                                   by = c("month", "total")) {
  technology <- cer_choice(technology, names(SRES_SHEET), "technology")
  measure <- cer_choice(measure, names(SRES_XLSX), "measure")
  by <- cer_choice(by, c("month", "total"), "by")
  if (measure == "capacity" && technology %in% c("swh", "heat_pump")) {
    cli::cli_abort(c("The Regulator gives no capacity for {.val {technology}}.",
                     "i" = "Use {.code measure = \"installations\"}."), call = NULL)
  }
  if (!is.null(postcode)) {
    postcode <- cer_postcode(postcode)
    if (length(postcode) == 0L || any(!grepl("^[0-9]{4}$", postcode))) {
      cli::cli_abort("{.arg postcode} must be postcodes of four digits, such as {.val 2000}.", call = NULL)
    }
  }
  title <- paste("SRES", measure, "by postcode")
  file <- cer_file(SRES_XLSX[[measure]], title)
  what <- paste0(title, ", ", SRES_SHEET[[technology]])
  wide <- sres_sheet(file, technology, what)
  if (!is.null(postcode)) {
    gone <- setdiff(postcode, wide$postcode)
    if (length(gone) > 0L) {
      cli::cli_warn("The Regulator lists nothing of this kind for postcode{?s} {.val {gone}}.")
    }
    wide <- wide[wide$postcode %in% postcode, , drop = FALSE]
  }
  figure <- if (measure == "installations") measure else if (technology == "battery") "capacity_kwh" else "capacity_kw"
  if (by == "total") {
    df <- wide[c("postcode", "period_2001_2010", "total")]
  } else {
    month <- setdiff(names(wide), c("postcode", "period_2001_2010", "total"))
    df <- data.frame(postcode = rep(wide$postcode, times = length(month)),
                     month = rep(as.Date(month), each = nrow(wide)),
                     figure = as.numeric(unlist(wide[month], use.names = FALSE)))
    df <- df[order(df$postcode, df$month), , drop = FALSE]
  }
  names(df)[3L] <- figure
  new_cer_tbl(df, file, what)
}

# One sheet: a row per postcode, with `postcode`, a column for each month named by its
# first day, `period_2001_2010` and `total`.
sres_sheet <- function(file, technology, what) {
  if (!SRES_SHEET[[technology]] %in% readxl::excel_sheets(file$path)) {
    cer_changed(what, "The workbook has no such sheet.")
  }
  df <- cer_read(file, header = "postcode$", sheet = SRES_SHEET[[technology]])
  # "Jan 2011 - Installation Quantity" is by now "jan_2011_installation_quantity".
  part <- regmatches(names(df), regexec("^([a-z]{3})_(20[0-9]{2})_", names(df)))
  month <- vapply(part, function(p) {
    m <- if (length(p) == 3L) match(p[2L], tolower(month.abb)) else NA
    if (is.na(m)) NA_character_ else sprintf("%s-%02d-01", p[3L], m)
  }, "")
  code <- grep("postcode$", names(df))
  before <- grep("^historic_total", names(df))
  total <- grep("^total", names(df))
  dated <- which(!is.na(month))
  if (length(code) != 1L || length(total) != 1L || length(before) > 1L || length(dated) == 0L ||
      anyDuplicated(month[dated]) || !setequal(c(code, before, total, dated), seq_along(df))) {
    cer_changed(what, "Its columns are not a postcode, months and totals.")
  }
  postcode <- cer_postcode(df[[code]])
  # Notes and a grand total can follow the last postcode.
  df <- df[grepl("^[0-9]{4}$", postcode), , drop = FALSE]
  number <- function(i) cer_number(df[[i]], names(df)[i])
  out <- data.frame(postcode = postcode[grepl("^[0-9]{4}$", postcode)])
  out$period_2001_2010 <- if (length(before) == 1L) number(before) else 0
  out[month[dated]] <- lapply(dated, number)
  out$total <- number(total)
  if (anyDuplicated(out$postcode)) {
    sums <- rowsum(out[-1L], out$postcode)
    out <- cbind(postcode = rownames(sums), sums)
  }
  gap <- abs(rowSums(out[-c(1L, ncol(out))]) - out$total)
  off <- sum(is.na(gap) | gap > pmax(1, 0.001 * out$total))
  if (off > 0L) {
    cli::cli_warn(c("In {what}, the months do not add up to the Regulator's own total for {off} postcode{?s}.",
                    "i" = "The total given here is the Regulator's."))
  }
  rownames(out) <- NULL
  out
}
