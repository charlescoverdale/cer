# Renewable Energy Target: power stations (large scale) and installations by
# postcode (small scale).

LRET_PAGE <- paste0(CER_REPORTS, "/large-scale-renewable-energy-data")
# Stations approved up to the end of last year, and those approved this year.
LRET_PAST_CSV <- "https://cer.gov.au/document/historical-accredited-power-stations-and-projects-0"
LRET_THIS_YEAR_CSV <- "https://cer.gov.au/document/power-stations-and-projects-accredited"

SRES_XLSX <- c(
  installations = "https://cer.gov.au/document/sres-postcode-data-installations-2011-to-present-and-totals",
  capacity = "https://cer.gov.au/document/sres-postcode-data-capacity-2011-to-present-and-totals"
)
SRES_SHEET <- c(solar_pv = "SGU-Solar", swh = "SWH-Solar", heat_pump = "SWH-Air Source Heat Pump",
                battery = "SGU-Battery", wind = "SGU-Wind", hydro = "SGU-Hydro")

#' Accredited renewable power stations
#'
#' Power stations accredited under the Large-scale Renewable Energy Target
#' (LRET), which can create Large-scale Generation Certificates (LGCs) for the
#' electricity they generate.
#'
#' The Regulator publishes the stations approved up to the end of last year in
#' one file, and those approved since in another. This function joins them. In
#' January and February, before the Regulator moves last year's stations across,
#' some may be missing.
#'
#' @section Adding up capacity:
#' Some rows should be left out of a total. Coal power stations that have burned
#' biomass are listed with their whole capacity, and `comment` says that it is
#' not counted. `suspension_status` marks the stations that are suspended.
#'
#' @param technology Text to look for in the fuel source, ignoring case:
#'   `"solar"`, `"wind"`, `"hydro"` or `"biomass"`. Several are matched as "any
#'   of". `NULL` keeps everything.
#' @param state Australian states to keep, as codes or names.
#'
#' @return A [cer_tbl][print.cer_tbl] with one row per power station:
#'   `accreditation_code`, `power_station_name`, `state`, `installed_capacity`
#'   (megawatts), `postcode` (text), `fuel_source_s`,
#'   `accreditation_start_date`, `approval_date`, `suspension_status`,
#'   `baseline_mwh` and `comment`. Only stations approved this year have an
#'   `approval_date`, and only the others have the last three columns.
#'
#' @source Clean Energy Regulator, Large-scale renewable energy data,
#'   <https://cer.gov.au/markets/reports-and-data/large-scale-renewable-energy-data>.
#'   Licensed under CC BY 4.0. The target is set up by the *Renewable Energy
#'   (Electricity) Act 2000*.
#' @family renewable energy
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try({
#'   s <- cer_lgc_power_stations(technology = "solar", state = "VIC")
#'   sum(s$installed_capacity)
#' })
#' options(op)
#' }
cer_lgc_power_stations <- function(technology = NULL, state = NULL) {
  state <- cer_state_code(state)
  past_file <- cer_file(LRET_PAST_CSV, "accredited power stations to the end of last year")
  past <- lret_table(past_file)
  new_file <- tryCatch(
    cer_file(LRET_THIS_YEAR_CSV, "power stations accredited this year"),
    cer_missing = function(e) {
      cli::cli_warn("The CER has no list of power stations accredited this year at the moment, so any are missing.")
      NULL
    }
  )
  df <- past
  if (!is.null(new_file)) {
    new <- lret_table(new_file)
    df <- rbind(past, new[!new$accreditation_code %in% past$accreditation_code, ])
  }
  match <- cer_contains(df$fuel_source_s, technology, "technology")
  if (!any(match)) {
    cli::cli_warn(c("No power station has {.val {technology}} as its fuel source.",
                    "i" = "The list has {.val {sort(unique(df$fuel_source_s))}}."))
  }
  if (!is.null(state)) match <- match & df$state %in% state
  new_cer_tbl(df[match, , drop = FALSE], past_file, "LRET accredited power stations")
}

lret_table <- function(file) {
  df <- cer_read(file, header = "^Power station name$")
  names(df)[names(df) == "installed_capacity_mw"] <- "installed_capacity"
  out <- data.frame(row.names = seq_len(nrow(df)))
  for (column in c("accreditation_code", "power_station_name", "state", "installed_capacity", "postcode",
                   "fuel_source_s", "accreditation_start_date")) {
    out[[column]] <- cer_need(df, column, "The list of accredited power stations")
  }
  gone <- rep(NA_character_, nrow(df))
  for (column in c("approval_date", "suspension_status", "baseline_mwh", "comment")) {
    out[[column]] <- df[[column]] %||% gone
  }
  out$installed_capacity <- cer_number(out$installed_capacity, "installed_capacity")
  out$baseline_mwh <- cer_number(out$baseline_mwh, "baseline_mwh")
  out$accreditation_start_date <- cer_date(out$accreditation_start_date)
  out$approval_date <- cer_date(out$approval_date)
  out$postcode <- cer_postcode(out$postcode)
  out
}

#' Rooftop solar, batteries and water heaters by postcode
#'
#' Small systems installed under the Small-scale Renewable Energy Scheme (SRES)
#' in each postcode and month since January 2011, as a number of systems or as
#' capacity.
#'
#' @section What the figures count:
#' A system is counted once certificates have been created for it. The Regulator
#' says that this includes upgrades and replacements, and that systems no longer
#' in use are not taken off, so a total is not the number of systems working
#' today. Owners have 12 months to create certificates, so figures for this year
#' and last year will go on rising.
#'
#' @param technology One of `"solar_pv"` (solar panels, the default), `"swh"`
#'   (solar water heaters), `"heat_pump"` (air source heat pump water heaters),
#'   `"battery"` (from July 2025), `"wind"` or `"hydro"`.
#' @param postcode Postcodes to keep. They are text of four digits, and `800` is
#'   read as `"0800"`. `NULL` keeps all.
#' @param measure `"installations"` (the default) for the number of systems, or
#'   `"capacity"`. The Regulator gives no capacity for water heaters and heat
#'   pumps.
#' @param by `"month"` (the default), or `"total"` for one row per postcode.
#'
#' @return A [cer_tbl][print.cer_tbl]. With `by = "month"` it has one row per
#'   postcode and month: `postcode`, `month` (its first day) and the figure. With
#'   `by = "total"` it has one row per postcode: `postcode`, `period_2001_2010`
#'   (which the Regulator only gives as a total) and the figure for all years.
#'
#'   The name of the figure says what it is: `installations`, `capacity_kw`, or
#'   for batteries `capacity_kwh`, the energy they can store. For wind and hydro,
#'   months with no installations anywhere in Australia are left out. A few
#'   systems are under postcode `"0000"`, which is not a real one.
#'
#' @source Clean Energy Regulator, Small-scale installation postcode data,
#'   <https://cer.gov.au/markets/reports-and-data/small-scale-installation-postcode-data>.
#'   Licensed under CC BY 4.0. The scheme is set up by the *Renewable Energy
#'   (Electricity) Act 2000*.
#' @family renewable energy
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
  technology <- match.arg(technology)
  measure <- match.arg(measure)
  by <- match.arg(by)
  if (measure == "capacity" && technology %in% c("swh", "heat_pump")) {
    cli::cli_abort(c("The CER gives no capacity for {.val {technology}}.",
                     "i" = "Use {.code measure = \"installations\"}."), call = NULL)
  }
  if (!is.null(postcode)) {
    postcode <- cer_postcode(postcode)
    if (length(postcode) == 0L || anyNA(postcode) || any(!grepl("^[0-9]{4}$", postcode))) {
      cli::cli_abort("{.arg postcode} must be postcodes of four digits, such as {.val 2000}.", call = NULL)
    }
  }
  title <- paste("SRES", if (measure == "capacity") "capacity" else "installations", "by postcode")
  file <- cer_file(SRES_XLSX[[measure]], title)
  what <- paste0(title, ", ", SRES_SHEET[[technology]])
  wide <- sres_sheet(file, technology, what)
  if (!is.null(postcode)) {
    gone <- setdiff(postcode, wide$postcode)
    if (length(gone) > 0L) {
      cli::cli_warn("The CER lists nothing of this kind for postcode{?s} {.val {gone}}.")
    }
    wide <- wide[wide$postcode %in% postcode, , drop = FALSE]
  }
  figure <- if (measure == "installations") "installations" else if (technology == "battery") "capacity_kwh" else "capacity_kw"
  if (by == "total") {
    df <- wide[c("postcode", "period_2001_2010", "total")]
    names(df)[3L] <- figure
  } else {
    month <- setdiff(names(wide), c("postcode", "period_2001_2010", "total"))
    df <- data.frame(postcode = rep(wide$postcode, times = length(month)),
                     month = rep(as.Date(month), each = nrow(wide)),
                     figure = as.numeric(unlist(wide[month], use.names = FALSE)))
    names(df)[3L] <- figure
    df <- df[order(df$postcode, df$month), , drop = FALSE]
  }
  new_cer_tbl(df, file, what)
}

# One sheet: a row per postcode, with `postcode`, a column for each month named
# by its first day, `period_2001_2010` and `total`.
sres_sheet <- function(file, technology, what) {
  sheets <- readxl::excel_sheets(file$path)
  if (!SRES_SHEET[[technology]] %in% sheets) {
    cli::cli_abort(c("The CER's workbook has no sheet {.val {SRES_SHEET[[technology]]}}. It has {.val {sheets}}.",
                     "i" = "Please report it at {.url https://github.com/charlescoverdale/cer/issues}."),
                   class = "cer_layout_error", call = NULL)
  }
  df <- cer_read(file, header = "postcode$", sheet = SRES_SHEET[[technology]])
  column <- names(df)
  month <- cer_month(sub("^([a-z]{3})_([0-9]{4})_.*$", "\\1-\\2", column))
  code <- grep("postcode$", column)
  before <- grep("^historic_total", column)
  total <- grep("^total", column)
  known <- c(code, before, total, which(!is.na(month)))
  if (length(code) != 1L || length(total) != 1L || length(before) > 1L || anyDuplicated(month[!is.na(month)]) ||
      !setequal(known, seq_along(column))) {
    cli::cli_abort(c("The columns of {what} have changed, and this version of cer cannot read them.",
                     "i" = "Please report it at {.url https://github.com/charlescoverdale/cer/issues}."),
                   class = "cer_layout_error", call = NULL)
  }
  out <- data.frame(postcode = cer_postcode(df[[code]]))
  # Notes and a grand total can follow the last postcode.
  keep <- !is.na(out$postcode) & grepl("^[0-9]{4}$", out$postcode)
  out$period_2001_2010 <- if (length(before) == 1L) cer_number(df[[before]], "historic_total") else 0
  for (i in which(!is.na(month))) out[[format(month[i])]] <- cer_number(df[[i]], column[i])
  out$total <- cer_number(df[[total]], "total")
  out <- out[keep, , drop = FALSE]
  if (anyDuplicated(out$postcode)) {
    out <- stats::aggregate(out[-1L], by = out["postcode"], FUN = sum)
  }
  gap <- abs(rowSums(out[setdiff(names(out), c("postcode", "total"))]) - out$total)
  if (any(is.na(gap) | gap > pmax(1, 0.001 * out$total))) {
    cli::cli_warn(c("In {what}, the months do not add up to the CER's own total for {sum(is.na(gap) | gap > pmax(1, 0.001 * out$total))} postcode{?s}.",
                    "i" = "The total given here is the CER's."))
  }
  rownames(out) <- NULL
  out
}
