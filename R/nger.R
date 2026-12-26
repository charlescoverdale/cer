# National Greenhouse and Energy Reporting (NGER) scheme.

NGER_CORPORATE_COLUMNS <- c(
  organisation_name = "^(registered_corporations|controlling_corporation(_name)?|organisation_name)$",
  identifying_details = "^(abn|identifying_details)$",
  total_scope_1_emissions_t_co2_e = "^scope_1$|total_scope_1_(greenhouse_gas_)?emissions?_t_co2_(e|3)$",
  total_scope_2_emissions_t_co2_e = "^scope_2$|total_scope_2_(greenhouse_gas_)?emissions?_t_co2_(e|3)$",
  net_energy_consumed_gj = "net_energy_consumed_gj$",
  total_energy_consumed_gj = "^energy_consumed$|total_energy_consum(ed|ption)(_3)?_gj$",
  important_notes = "^important_notes$"
)

#' Emissions and energy use of companies
#'
#' Scope 1 and scope 2 emissions and energy use of each company, or group of
#' companies, that has to publish them under the National Greenhouse and Energy
#' Reporting (NGER) scheme. Only those above a threshold are published.
#'
#' @section Comparing years:
#' The Regulator has changed the names of the columns several times. This
#' function gives every year the same ones. Two things did change:
#' * up to 2011-12 the energy figure is total energy consumed, and from 2012-13
#'   it is net energy consumed, which leaves out energy that was turned into
#'   another kind. They are in separate columns. (The 2012-13 file calls its
#'   figure "total", but the Regulator's page for that year says that it is
#'   net, and the figures agree with the page.);
#' * company numbers are only given from 2013-14.
#'
#' Do not add companies up to get a national total. Scope 2 emissions of one
#' company are scope 1 emissions of a power station that may belong to another.
#'
#' @param year A financial year, as the year it ends in (`2025`) or as text
#'   (`"2024-25"`), from 2008-09. `NULL`, the default, gives the newest.
#'
#' @return A [cer_tbl][print.cer_tbl] with one row per company or group:
#'   * `organisation_name`;
#'   * `identifying_details`: the company's ABN or ACN, as text without spaces;
#'   * `total_scope_1_emissions_t_co2_e`, `total_scope_2_emissions_t_co2_e`:
#'     tonnes of carbon dioxide equivalent. Scope 2 is location-based: see
#'     [cer_nger_scope()];
#'   * `net_energy_consumed_gj`, `total_energy_consumed_gj`: gigajoules, one of
#'     them missing;
#'   * `important_notes`: the reason, if a company's figures are withheld;
#'   * `financial_year`.
#'
#' @source Clean Energy Regulator, NGER reporting data and registers,
#'   <https://cer.gov.au/markets/reports-and-data/nger-reporting-data-and-registers>.
#'   Licensed under CC BY 4.0.
#' @family nger
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try({
#'   x <- cer_nger_corporate(2025)
#'   x <- x[order(-x$total_scope_1_emissions_t_co2_e), ]
#'   head(x[c("organisation_name", "total_scope_1_emissions_t_co2_e")])
#' })
#' options(op)
#' }
cer_nger_corporate <- function(year = NULL) {
  file <- yearly_file("corporate", year)
  title <- paste("NGER corporate emissions and energy data,", cer_fy(file$year))
  df <- cer_read(file, header = "^(Registered Corporation|Controlling corporation|Organisation name)")
  # 2011-12 also gives the sum of the two scopes, which is not needed.
  df$scope_1_2 <- NULL
  df <- cer_standard(df, NGER_CORPORATE_COLUMNS, title,
                     c("organisation_name", "total_scope_1_emissions_t_co2_e", "total_scope_2_emissions_t_co2_e"))
  if (file$year == 2013L) {
    # Labelled "Total Energy Consumed", but net: see the help.
    df$net_energy_consumed_gj <- df$total_energy_consumed_gj
    df$total_energy_consumed_gj <- NA_character_
  }
  number <- grep("_t_co2_e$|_gj$", names(df), value = TRUE)
  df[number] <- Map(cer_number, df[number], number)
  df <- df[!is.na(df$organisation_name) & !grepl("^(grand )?total$", df$organisation_name, ignore.case = TRUE), ]
  df$identifying_details <- nger_id(df$identifying_details)
  df$financial_year <- cer_fy(file$year)
  new_cer_tbl(df, file, title)
}

NGER_ELECTRICITY_COLUMNS <- c(
  reporting_entity = "^(reporting_entity|controlling_corporation)$",
  facility_name = "^facility_name$",
  type = "^type$",
  state = "^state$",
  electricity_production_gj = "^electricity_production_gj$",
  electricity_production_mwh = "^electricity_production_mwh$",
  total_scope_1_emissions_t_co2_e = "scope_1(_emissions)?_t_co2_e$",
  total_scope_2_emissions_t_co2_e = "scope_2(_emissions)?_t_co2_e(_2)?$",
  total_emissions_t_co2_e = "total_emissions_t_co2_e$",
  emission_intensity_t_co2_e_mwh = "^emission_intensity",
  grid_connected = "^grid_connected2?$",
  grid = "^grid$",
  primary_fuel = "^primary_fuel$",
  important_notes = "^important_notes$"
)

#' Emissions and output of power stations
#'
#' Electricity produced and emissions of each power station that has to report
#' under the National Greenhouse and Energy Reporting (NGER) scheme.
#'
#' @section Totals:
#' The Regulator's files mix three kinds of row: power stations (`type` is
#' `"F"`), groups of small ones reported together (`"FA"`, up to 2016-17), and
#' the total for each company (`"C"`). Adding up a column of the raw file counts
#' everything twice. This function returns the power stations and groups, whose
#' sum is right, unless `totals = TRUE`. The grand totals at the end of some
#' files are always left out.
#'
#' @param year A financial year, as the year it ends in (`2025`) or as text
#'   (`"2024-25"`), from 2012-13. `NULL`, the default, gives the newest.
#' @param facility Text to look for in the name of the power station, ignoring
#'   case. Several are matched as "any of".
#' @param totals `TRUE` to include the rows with company totals.
#'
#' @return A [cer_tbl][print.cer_tbl] with one row per power station: `reporting_entity`,
#'   `facility_name`, `type`, `state`, `electricity_production_gj`,
#'   `electricity_production_mwh`, `total_scope_1_emissions_t_co2_e`,
#'   `total_scope_2_emissions_t_co2_e`, `total_emissions_t_co2_e`,
#'   `emission_intensity_t_co2_e_mwh`, `grid_connected` (`"On"` or `"Off"`),
#'   `grid`, `primary_fuel`, `important_notes` and `financial_year`.
#'
#'   The files for 2012-13 and 2013-14 do not give the state, megawatt hours,
#'   intensity, grid or fuel, which are missing for those years.
#' @source Clean Energy Regulator, NGER reporting data and registers,
#'   <https://cer.gov.au/markets/reports-and-data/nger-reporting-data-and-registers>.
#'   Licensed under CC BY 4.0.
#' @family nger
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try({
#'   e <- cer_nger_electricity(2025)
#'   tapply(e$electricity_production_mwh, e$primary_fuel, sum)
#' })
#' options(op)
#' }
cer_nger_electricity <- function(year = NULL, facility = NULL, totals = FALSE) {
  if (!is.logical(totals) || length(totals) != 1L || is.na(totals)) {
    cli::cli_abort("{.arg totals} must be TRUE or FALSE.", call = NULL)
  }
  file <- yearly_file("electricity", year)
  title <- paste("NGER electricity sector data,", cer_fy(file$year))
  df <- cer_read(file, header = "^Facility name$")
  df <- cer_standard(df, NGER_ELECTRICITY_COLUMNS, title,
                     c("reporting_entity", "facility_name", "type", "electricity_production_gj",
                       "total_scope_1_emissions_t_co2_e", "total_scope_2_emissions_t_co2_e"))
  df <- nger_electricity_rows(df, title)
  if (!totals) df <- df[df$type != "C", , drop = FALSE]
  df <- df[cer_contains(df$facility_name, facility, "facility"), , drop = FALSE]
  df$financial_year <- cer_fy(file$year)
  new_cer_tbl(df, file, title)
}

# Drop the grand totals, convert the numbers, and check that the power stations
# add up to the company totals. That is what shows that no row was lost.
nger_electricity_rows <- function(df, title) {
  df <- df[!grepl("^(grand|grid[- ]connected) +total", df$reporting_entity, ignore.case = TRUE), ]
  unknown <- is.na(df$type) | !df$type %in% c("F", "FA", "C")
  if (any(unknown)) {
    cli::cli_abort(c("{title} has {sum(unknown)} row{?s} that {?is/are} neither a power station nor a company total.",
                     "i" = "Please report it at {.url https://github.com/charlescoverdale/cer/issues}."),
                   class = "cer_layout_error", call = NULL)
  }
  number <- grep("^electricity_production|_t_co2_e(_mwh)?$", names(df), value = TRUE)
  df[number] <- Map(cer_number, df[number], number)
  total <- df$type == "C"
  for (column in c("electricity_production_gj", "total_scope_1_emissions_t_co2_e")) {
    stations <- sum(df[[column]][!total], na.rm = TRUE)
    companies <- sum(df[[column]][total], na.rm = TRUE)
    if (companies > 0 && abs(stations / companies - 1) > 0.001) {
      cli::cli_warn(c(
        "In {title}, the power stations add up to {format(stations, big.mark = ',')} for {.field {column}} and the company totals to {format(companies, big.mark = ',')}.",
        "i" = "The CER's file does not agree with itself."
      ))
    }
  }
  df
}
