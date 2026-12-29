# Safeguard Mechanism: yearly facility data, and what the Safeguard Rule sets.

# The names used from 2023-24, and what each was called before. Everything the CER has
# published since 2016-17 has a place here.
SAFEGUARD_COLUMNS <- c(
  facility_name = "^facility_name$",
  responsible_emitter = "^responsible_emitter$",
  responsible_emitter_abn_acn = "^responsible_emitter_abn_acn$",
  state_territory_of_operation = "^state(_territory)?_of_operation$",
  anzsic = "^anzsic$",
  type_of_baseline = "^type_of_baseline$",
  erc = "^erc$",
  baseline_emissions_number = "^baseline(_emissions)?_number$",
  covered_emissions = "^(reported_)?covered_emissions$",
  borrowing_adjustment_amount = "^borrowing_adjustment_amount$",
  accus_issued = "^(accus|australian_carbon_credit_units)_issued$",
  accus_deemed_surrendered = "^accus_deemed_surrender(ed)?$",
  accus_surrendered = "^(accus|australian_carbon_credit_units)_surrendered$",
  smcs_surrendered = "^smcs_surrendered$",
  net_emissions_number = "^net_emissions_number$",
  net_position_number = "^net_position_number$",
  smcs_issued = "^smcs_issued$",
  units_relinquished = "^units_relinquished$",
  mymp_baseline_number = "^(mymp_baseline_number|multi_year_baseline_number_cumulative)$",
  cumulative_mymp_net_emissions_number =
    "^(cumulative_mymp_net_emissions_number|mymp_net_emissions_number|multi_year_net_emissions_number_cumulative)$",
  cumulative_mymp_net_position_number = "^cumulative_mymp_net_position_number$",
  mymp_start_date = "^multi_year_monitoring_period_start_date",
  mymp_end_date = "^multi_year_monitoring_period_end_date",
  excess_emissions_start_date = "^excess_emissions_situation_start_date",
  excess_emissions_end_date = "^excess_emissions_situation_end_date",
  ghg_carbon_dioxide = "^ghg_carbon_dioxide$",
  ghg_methane = "^ghg_methane$",
  ghg_nitrous_oxide = "^ghg_nitrous_oxide$",
  ghg_other = "^ghg_other$",
  notes = "^notes$"
)
SAFEGUARD_TEXT <- c("facility_name", "responsible_emitter", "responsible_emitter_abn_acn",
                    "state_territory_of_operation", "anzsic", "type_of_baseline", "notes")

#' Australia's largest emitters and their limits
#'
#' Emissions, baseline and credits of each facility under the Safeguard Mechanism, for
#' one financial year. The Mechanism sets a limit, called a baseline, for industrial
#' sites that emit more than 100,000 tonnes of carbon dioxide equivalent a year. If a
#' facility emits more than its baseline, its operator has to make up the difference, for
#' example by surrendering carbon credits.
#'
#' @section What is counted:
#' Covered emissions are a facility's direct (scope 1) emissions, with a few exceptions.
#' Power stations connected to the main grids are not here, because one limit covers all
#' of them together: see [cer_nger_electricity()] for their emissions.
#'
#' From 2023-24 the table also lists facilities that are below the threshold and can
#' still earn credits. The Regulator leaves them out of its totals. Keep the rows where
#' `eligible_only` is `FALSE` to do the same: in 2024-25 that gives its 208 facilities
#' and 132.8 million tonnes.
#'
#' @section Comparing years:
#' Every year has the same columns, so years can be stacked with `rbind()`. Columns that
#' the Regulator did not publish in a year are missing throughout. The Mechanism was
#' reformed on 1 July 2023, and `regime` says which side of that a year is on. Baselines
#' were set by different rules before and after. Since the reform the formula has a factor
#' that falls every year, `erc`. A baseline can still rise, for example when a site
#' produces more. See `vignette("safeguard-reform", package = "cer")`.
#'
#' @section Multi-year monitoring periods:
#' A facility in such a period is held to its baseline over several years together. For
#' 2017-18 to 2022-23 the Regulator then gives no baseline or net emissions for the
#' single year, and both are missing.
#'
#' @param year A financial year, as the year it ends in (`2025`) or as text
#'   (`"2024-25"`), from 2016-17. `NULL`, the default, gives the newest.
#'
#' @return A data frame with one row per facility (see [print.cer_tbl()]). If the operator
#'   changed during the year there is a row for each. Amounts are tonnes of carbon
#'   dioxide equivalent, or units (one unit is one tonne).
#'   * `facility_name`, `responsible_emitter` (the operator),
#'     `responsible_emitter_abn_acn` (to 2022-23), `state_territory_of_operation`,
#'     `anzsic` (industry, from 2023-24);
#'   * `type_of_baseline`: to 2022-23, in that year's own words;
#'   * `erc`: the emissions reduction contribution, from 2023-24. This is the factor in
#'     the formula for the baseline that falls every year;
#'   * `baseline_emissions_number`, `covered_emissions`, `borrowing_adjustment_amount`;
#'   * `accus_issued`, `accus_deemed_surrendered`, `accus_surrendered`,
#'     `smcs_surrendered`: Australian carbon credit units (ACCUs) and Safeguard
#'     Mechanism credit units (SMCs);
#'   * `net_emissions_number`: covered emissions plus ACCUs issued, less units surrendered
#'     or deemed surrendered;
#'   * `net_position_number`: net emissions less the baseline, so a facility above its
#'     baseline has a positive number;
#'   * `smcs_issued`: credits earned by staying below the baseline, and
#'     `units_relinquished`;
#'   * `mymp_baseline_number`, `cumulative_mymp_net_emissions_number`,
#'     `cumulative_mymp_net_position_number`, `mymp_start_date`, `mymp_end_date`: for
#'     multi-year monitoring periods;
#'   * `excess_emissions_start_date`, `excess_emissions_end_date`: to 2022-23;
#'   * `ghg_carbon_dioxide`, `ghg_methane`, `ghg_nitrous_oxide`, `ghg_other`: covered
#'     emissions by gas, from 2023-24;
#'   * `notes`, `financial_year`;
#'   * `regime`: `"pre_reform"` or `"post_reform"`;
#'   * `eligible_only`: `TRUE` for a facility that is only listed because it can earn
#'     credits (section 58B of the Rule), which the Regulator says in `notes`;
#'   * `teba_declared`: `TRUE` if the facility has a trade-exposed baseline-adjusted
#'     determination for the year, which makes its `erc` fall more slowly. This comes
#'     from a list in the package. If a facility's `erc` says that it should be in the
#'     list and it is not, this is missing, with a warning.
#'
#' @source Clean Energy Regulator, Safeguard data,
#'   <https://cer.gov.au/markets/reports-and-data/safeguard-data>. Licensed under CC BY
#'   4.0. The Mechanism is set up by the *National Greenhouse and Energy Reporting Act
#'   2007* and the *National Greenhouse and Energy Reporting (Safeguard Mechanism) Rule
#'   2015*.
#' @family Safeguard Mechanism
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try({
#'   s <- cer_safeguard_facilities(2025)
#'   s <- s[order(-s$covered_emissions), ]
#'   head(s[c("facility_name", "covered_emissions", "baseline_emissions_number")])
#' })
#' options(op)
#' }
cer_safeguard_facilities <- function(year = NULL) {
  file <- yearly_file("safeguard", year)
  title <- paste("Safeguard facilities,", cer_fy(file$year))
  df <- safeguard_table(cer_read(file, header = YEARLY$safeguard$header), title)
  df$financial_year <- cer_fy(file$year)
  df$regime <- if (file$year <= 2023L) "pre_reform" else "post_reform"
  df$eligible_only <- safeguard_eligible(df$notes, file$year, title)
  df$teba_declared <- safeguard_teba(df, file$year)
  new_cer_tbl(df, file, title)
}

# Facilities that are listed only because they can earn credits. Since the reform the
# Regulator says so in a note, and every year so far has had some.
safeguard_eligible <- function(notes, year, title) {
  out <- grepl("under (section |s ?)?58 ?\\(?B", notes, ignore.case = TRUE)
  if (year > 2023L && !any(out)) {
    cli::cli_warn(c(
      "No facility in {title} has the note that marks those the scheme does not cover.",
      "i" = "The Regulator may have changed its words, so totals may be too high. See the column {.code notes}."
    ), call = NULL)
  }
  out
}

safeguard_table <- function(df, title) {
  df <- cer_standard(df, SAFEGUARD_COLUMNS, title,
                     c("facility_name", "responsible_emitter", "state_territory_of_operation",
                       "baseline_emissions_number", "covered_emissions", "accus_surrendered",
                       "net_emissions_number"))
  dates <- grep("_date$", names(SAFEGUARD_COLUMNS), value = TRUE)
  numbers <- setdiff(names(SAFEGUARD_COLUMNS), c(SAFEGUARD_TEXT, dates))
  df[dates] <- Map(cer_date, df[dates], dates)
  df[numbers] <- Map(cer_number, df[numbers], numbers)
  df$responsible_emitter_abn_acn <- gsub(" ", "", df$responsible_emitter_abn_acn, fixed = TRUE)
  df$state_territory_of_operation <- gsub(" *[/;] *", "; ", df$state_territory_of_operation)
  safeguard_check(df, title)
  df
}

# Net emissions are defined by the other columns. If they no longer follow, a column has
# been misread or has changed its meaning.
safeguard_check <- function(df, title) {
  zero <- function(x) ifelse(is.na(x), 0, x)
  net <- df$covered_emissions + zero(df$accus_issued) - zero(df$accus_deemed_surrendered) -
    zero(df$accus_surrendered) - zero(df$smcs_surrendered)
  off <- sum(abs(df$net_emissions_number - net) > 1, na.rm = TRUE)
  if (off > 0.05 * nrow(df)) {
    cli::cli_warn(c("{title}: net emissions do not follow from the other columns for {off} of {nrow(df)} facilities.",
                    "i" = "Please report it at {.url {CER_ISSUES}}."))
  }
}

# Is each facility trade-exposed baseline-adjusted in this year? The package's copy of
# the CER's list says so. A facility whose ERC is above the default but which is not in
# the list means that the list is out of date (or that the facility used to be in it,
# under section 33(2) of the Rule).
safeguard_teba <- function(df, year) {
  list <- bundled_read("safeguard_teba_facilities.csv")
  start <- sprintf("%d-07-01", year - 1L)
  plain <- function(x) gsub("[[:space:]]+", " ", trimws(tolower(x)))
  name <- plain(df$facility_name)
  covered <- list$start_date <= start & list$end_date >= sprintf("%d-06-30", year)
  out <- name %in% plain(list$facility_name[covered])
  odd <- year >= 2024L & !out & !is.na(df$erc) & df$erc > safeguard_default_erc(year - 1L) + 1e-6 &
    !name %in% plain(list$facility_name[list$start_date < start])
  if (any(odd)) {
    cli::cli_warn(c(
      "{sum(odd)} facilit{?y/ies} seem{?s/} to have a trade-exposed baseline but {?is/are} not in the package's list, so {.field teba_declared} is missing: {.val {df$facility_name[odd]}}.",
      "i" = "The Regulator's list is at {.url https://cer.gov.au/markets/reports-and-data/safeguard-data/trade-exposed-baseline-adjusted-facility-data}."
    ))
    out[odd] <- NA
  }
  out
}

# --- The Rule ----------------------------------------------------------------

# Section 31 of the Rule: the default emissions reduction contribution for the financial
# year starting in July of each year.
SAFEGUARD_ERC <- c("2023" = 0.951, "2024" = 0.902, "2025" = 0.853, "2026" = 0.804,
                   "2027" = 0.755, "2028" = 0.706, "2029" = 0.657)

safeguard_default_erc <- function(start) {
  vapply(start, function(y) {
    if (y < 2023L) return(NA_real_)
    if (y <= 2029L) return(SAFEGUARD_ERC[[as.character(y)]])
    # From then on the Rule takes off 0.03285 a year, down to zero. Rounding keeps
    # 2049-50 at exactly zero.
    max(round(SAFEGUARD_ERC[["2029"]] - 0.03285 * (y - 2029L), 5), 0)
  }, 0)
}

#' Default emissions intensities in the Safeguard Rule
#'
#' The default emissions intensity of each product in Schedule 1 of the Safeguard Rule:
#' how much the industry emits on average for one tonne, or other unit, of what it makes.
#' The Rule calls products "production variables".
#'
#' Eleven production variables are left out, because the Rule does not give one number
#' for them. For run-of-mine coal the default depends on the mine's own emissions, and for
#' petroleum refining on the fuel standards the refinery meets. The rest, such as renewable
#' diesel and rare earths, have no default.
#'
#' The table comes with the package. It was read from the compilation of the Rule named in
#' `source`. Later amendments can add products or change values.
#'
#' @return A data frame (see [print.cer_tbl()]) with `section` (of Schedule 1, as text),
#'   `production_variable`, `default_emissions_intensity`, `unit` (in the Rule's words,
#'   except that section 57 on electricity is shortened) and `source`.
#' @source *National Greenhouse and Energy Reporting (Safeguard Mechanism) Rule 2015*,
#'   <https://www.legislation.gov.au/F2015L01637/latest/text>. Based on content from the
#'   Federal Register of Legislation, licensed under CC BY 4.0. For the latest information
#'   on Australian Government legislation go to <https://www.legislation.gov.au>.
#' @family Safeguard Mechanism
#' @export
#' @examples
#' b <- cer_safeguard_industry_baselines()
#' b[b$production_variable %in% c("Aluminium", "Alumina"), 1:4]
cer_safeguard_industry_baselines <- function() {
  bundled_tbl(safeguard_products(), "safeguard_industry_baselines.csv")
}

safeguard_products <- function() {
  df <- bundled_read("safeguard_industry_baselines.csv")
  df$default_emissions_intensity <- as.numeric(df$default_emissions_intensity)
  df
}

#' How the default Safeguard baseline falls
#'
#' The baseline per unit of a product, year by year, using the default emissions intensity
#' and the default rate of decline in the Safeguard Rule:
#'
#' \deqn{b_t = EI \times ERC_t}{b[t] = EI * ERC[t]}
#'
#' \eqn{EI} is the default emissions intensity in Schedule 1. \eqn{ERC_t}{ERC[t]} is the
#' default emissions reduction contribution in section 31: 0.951 in 2023-24, falling by
#' 0.049 a year to 0.657 in 2029-30, and by 0.03285 a year after that until it reaches zero.
#'
#' @section Which facilities this describes:
#' Few facilities follow this path exactly before 2029-30.
#' * A facility that was already operating can move from its own emissions intensity to
#'   the default one over the years to 2029-30, so its baseline is a mix of the two
#'   (sections 11 to 13).
#' * A new facility uses the best practice intensity in Schedule 1 if there is one. So does
#'   an older one that starts to make something new.
#' * A trade-exposed facility can have a slower decline (section 34).
#' * A baseline that comes to less than 100,000 tonnes is raised to that, unless a borrowing
#'   adjustment is what brought it down (section 10).
#'
#' @param industry A product from [cer_safeguard_industry_baselines()], ignoring case, or its
#'   section number in Schedule 1 as text, such as `"7"` for aluminium.
#' @param from_year,to_year The first and last financial year, as the year they **start** in:
#'   `2023` is 2023-24, the first year of the reformed Mechanism.
#'
#' @return A data frame with `year` (the year it starts in), `financial_year`,
#'   `default_emissions_intensity`, `decline_factor` (\eqn{ERC_t}{ERC[t]}) and `baseline`, in
#'   tonnes of carbon dioxide equivalent per unit of the product.
#' @source *National Greenhouse and Energy Reporting (Safeguard Mechanism) Rule 2015*
#'   (F2015L01637), compilation of 31 August 2024, sections 10 to 13 and 31 to 34 and Schedule 1,
#'   <https://www.legislation.gov.au/F2015L01637/latest/text>.
#' @family Safeguard Mechanism
#' @export
#' @examples
#' cer_safeguard_baseline_trajectory("Aluminium")
#' cer_safeguard_baseline_trajectory("63", to_year = 2035)
cer_safeguard_baseline_trajectory <- function(industry, from_year = 2023, to_year = 2030) {
  if (!is.character(industry) || length(industry) != 1L || is.na(industry) || !nzchar(trimws(industry))) {
    cli::cli_abort("{.arg industry} must be one product or section number, as text.", call = NULL)
  }
  whole <- function(x) is.numeric(x) && length(x) == 1L && !is.na(x) && x == round(x)
  if (!whole(from_year) || !whole(to_year) || from_year > to_year || from_year < 2023 || to_year > 2100) {
    cli::cli_abort(c("{.arg from_year} and {.arg to_year} must be whole years from 2023, in order.",
                     "i" = "{.val {2023}} is the financial year 2023-24, when the decline began."), call = NULL)
  }
  b <- safeguard_products()
  hit <- b[tolower(b$production_variable) == tolower(trimws(industry)) | b$section == trimws(industry), , drop = FALSE]
  if (nrow(hit) == 0L) {
    near <- b$production_variable[grepl(tolower(trimws(industry)), tolower(b$production_variable), fixed = TRUE)]
    cli::cli_abort(c(
      "No product in Schedule 1 is called {.val {industry}}.",
      "i" = if (length(near) > 0L) "Did you mean {.or {.val {utils::head(near, 5L)}}}?",
      "i" = "{.run cer::cer_safeguard_industry_baselines()} lists all {nrow(b)}."
    ), call = NULL)
  }
  if (nrow(hit) > 1L) {
    cli::cli_abort(c("Schedule 1 has {nrow(hit)} products called {.val {industry}}. Use a section number instead.",
                     stats::setNames(paste0(hit$section, ": ", hit$unit), rep("*", nrow(hit)))), call = NULL)
  }
  years <- seq.int(as.integer(from_year), as.integer(to_year))
  erc <- safeguard_default_erc(years)
  data.frame(year = years, financial_year = cer_fy(years + 1L),
             default_emissions_intensity = hit$default_emissions_intensity,
             decline_factor = erc, baseline = hit$default_emissions_intensity * erc)
}
