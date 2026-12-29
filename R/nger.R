# National Greenhouse and Energy Reporting (NGER) scheme: companies and power stations.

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
#' Greenhouse gas emissions and energy use of each company, or group of companies, that
#' the National Greenhouse and Energy Reporting (NGER) scheme makes public, for one
#' financial year.
#'
#' @section Do not add companies up to a national total:
#' Scope 1 emissions come from a company's own sites. Scope 2 emissions come from making
#' the electricity that it buys, so they are also the scope 1 emissions of a power station,
#' which may belong to another company. A joint venture can be in the figures of more than
#' one partner: `important_notes` says so for Callide C in 2024-25. The scheme also leaves out farming, forestry, homes
#' and private cars.
#'
#' @section Comparing years:
#' Every year has the same columns, though the Regulator has renamed them several times.
#' Three things did change:
#' * a company is only listed if its scope 1 and scope 2 emissions together reach a
#'   threshold. It was 125,000 tonnes in 2008-09, 87,500 in 2009-10 and has been 50,000
#'   since;
#' * up to 2011-12 the energy figure is total energy consumed. From 2012-13 it is net, which
#'   leaves out energy that was turned into another kind. They are in separate columns. (The
#'   2012-13 file calls its figure "total". The Regulator's page for that year says that it
#'   is net.);
#' * company numbers are only given from 2013-14.
#'
#' @param year A financial year, as the year it ends in (`2025`) or as text (`"2024-25"`),
#'   from 2008-09. `NULL`, the default, gives the newest.
#'
#' @return A data frame with one row per company or group (see [print.cer_tbl()]):
#'   * `organisation_name`;
#'   * `identifying_details`: the company's ABN or ACN, as text without spaces;
#'   * `total_scope_1_emissions_t_co2_e`, `total_scope_2_emissions_t_co2_e`: tonnes of
#'     carbon dioxide equivalent. Scope 2 is the location-based figure, which every company
#'     has to report;
#'   * `net_energy_consumed_gj`, `total_energy_consumed_gj`: gigajoules, one of them missing;
#'   * `important_notes`: the Regulator's remarks, such as why a figure is withheld;
#'   * `financial_year`.
#'
#'   The Regulator has two more files for recent years, which are not read: holders of a
#'   reporting transfer certificate, and the market-based scope 2 emissions that some
#'   companies also report.
#'
#' @source Clean Energy Regulator, Annual NGER data publication,
#'   <https://cer.gov.au/markets/reports-and-data/annual-nger-data-publication>. Licensed
#'   under CC BY 4.0. The scheme is set up by the *National Greenhouse and Energy Reporting
#'   Act 2007*.
#' @family company and power station emissions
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
  df <- cer_read(file, header = YEARLY$corporate$header)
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
  df$identifying_details <- gsub(" ", "", df$identifying_details, fixed = TRUE)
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
#' Electricity produced and greenhouse gas emissions of each power station in the National
#' Greenhouse and Energy Reporting (NGER) scheme, for one financial year. A site counts as a
#' power station if making electricity is its main activity.
#'
#' @section Adding up:
#' Leave out the rows where `repeated` is `TRUE` first. A power station that belongs to a
#' joint venture is listed once for each partner that reports it, with the same figures every
#' time, and a message names those stations. In 2024-25 the other rows give the Regulator's
#' own total, 135,821,941 tonnes of scope 1 emissions. All rows give 139,521,017, because
#' Callide C is there twice.
#'
#' The Regulator's files also have a total for each company. Those rows are left out unless
#' `totals = TRUE`, and the grand totals at the end of some files always are.
#'
#' @param year A financial year, as the year it ends in (`2025`) or as text (`"2024-25"`),
#'   from 2012-13. `NULL`, the default, gives the newest.
#' @param facility Text to look for in the name of the power station, ignoring case. Several
#'   are matched as "any of". `NULL` keeps everything.
#' @param totals `TRUE` to include the rows with company totals.
#'
#' @return A data frame with one row per power station and company that reports it (see
#'   [print.cer_tbl()]):
#'   * `reporting_entity` (the company), `facility_name`;
#'   * `type`: `"F"` for a power station, `"FA"` for a group of small ones reported together
#'     (to 2016-17), `"C"` for a company total;
#'   * `state`, `grid_connected` (`"On"` or `"Off"`), `grid`, `primary_fuel`;
#'   * `electricity_production_gj`, `electricity_production_mwh`: the same output in gigajoules
#'     and in megawatt hours, including what the station used itself;
#'   * `total_scope_1_emissions_t_co2_e`, `total_scope_2_emissions_t_co2_e`,
#'     `total_emissions_t_co2_e`: tonnes of carbon dioxide equivalent;
#'   * `emission_intensity_t_co2_e_mwh`: scope 1 emissions per megawatt hour, rounded by the
#'     Regulator to two decimals;
#'   * `important_notes`, `financial_year`;
#'   * `repeated`: `TRUE` if an earlier row has the same station with the same figures.
#'
#'   The files for 2012-13 and 2013-14 do not give the state, megawatt hours, intensity, grid
#'   or fuel, which are missing for those years.
#' @source Clean Energy Regulator, Annual NGER data publication,
#'   <https://cer.gov.au/markets/reports-and-data/annual-nger-data-publication>. Licensed
#'   under CC BY 4.0. The scheme is set up by the *National Greenhouse and Energy Reporting
#'   Act 2007*.
#' @family company and power station emissions
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try({
#'   e <- cer_nger_electricity(2025)
#'   e <- e[!e$repeated, ]
#'   tapply(e$electricity_production_mwh, e$primary_fuel, sum)
#' })
#' options(op)
#' }
cer_nger_electricity <- function(year = NULL, facility = NULL, totals = FALSE) {
  facility <- cer_patterns(facility, "facility")
  if (!isTRUE(totals) && !isFALSE(totals)) cli::cli_abort("{.arg totals} must be TRUE or FALSE.", call = NULL)
  file <- yearly_file("electricity", year)
  title <- paste("NGER electricity sector data,", cer_fy(file$year))
  df <- cer_standard(cer_read(file, header = YEARLY$electricity$header), NGER_ELECTRICITY_COLUMNS, title,
                     c("reporting_entity", "facility_name", "type", "electricity_production_gj",
                       "total_scope_1_emissions_t_co2_e", "total_scope_2_emissions_t_co2_e"))
  df <- nger_electricity_rows(df, title)
  df$financial_year <- cer_fy(file$year)

  if (!totals) df <- df[df$type != "C", , drop = FALSE]
  for (f in facility) {
    if (!any(cer_contains(df$facility_name, f))) {
      cli::cli_warn("No power station in {title} has {.val {f}} in its name.")
    }
  }
  df <- df[cer_contains(df$facility_name, facility), , drop = FALSE]
  # Last, so that a station whose partners name it differently is not lost to `facility`.
  df$repeated <- nger_repeated(df)
  if (any(df$repeated)) {
    cli::cli_inform(c("i" = "Listed more than once, for each partner in a joint venture: {.val {unique(df$facility_name[df$repeated])}}. Leave out the rows where {.field repeated} is TRUE before adding up."))
  }
  new_cer_tbl(df, file, title)
}

# Drop the grand totals, convert the numbers, and check that the power stations add up to
# the company totals. That is what shows that no row was lost.
nger_electricity_rows <- function(df, title) {
  df <- df[!grepl("^(grand|grid[- ]connected) +total", df$reporting_entity, ignore.case = TRUE), ]
  unknown <- is.na(df$type) | !df$type %in% c("F", "FA", "C")
  if (any(unknown)) {
    cer_changed(title, paste0(sum(unknown), " of its rows are neither a power station nor a company total."))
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
        "i" = "The Regulator's file does not agree with itself."
      ))
    }
  }
  df
}

# Each partner in a joint venture can report the whole power station. Its name can differ a
# little between them, so output and emissions say which rows are the same. Leaving out the
# repeats gives the CER's grand totals: see tests/testthat/test-nger.R.
nger_repeated <- function(df) {
  gj <- df$electricity_production_gj
  key <- paste(gj, df$total_scope_1_emissions_t_co2_e, df$total_scope_2_emissions_t_co2_e)
  station <- which(df$type != "C" & !is.na(gj) & gj > 0)
  out <- rep(FALSE, nrow(df))
  out[station] <- duplicated(key[station])
  out
}
