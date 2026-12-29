# Australian carbon credit units (ACCUs): the project register, and the methods.

ACCU_REGISTER <- "https://cer.gov.au/document/accu-scheme-project-register-0"

#' Carbon credit projects
#'
#' Every project in the Clean Energy Regulator's register of the Australian Carbon
#' Credit Unit (ACCU) Scheme, with its proponent, method, location, crediting period
#' and the ACCUs issued to it in each financial year. One ACCU stands for one tonne of
#' carbon dioxide equivalent, stored or not emitted.
#'
#' The register is replaced at the same address when it is updated, so save a copy
#' if you need to repeat your work.
#'
#' @param state Australian states to keep, as codes or names (`"NSW"`,
#'   `c("VIC", "Queensland")`). A project in several states is kept if any of them
#'   matches. Projects listed as "Nation Wide" are only in the full register. `NULL`
#'   keeps everything.
#' @param method Text to look for in the title of the method, ignoring case, such as
#'   `"savanna"` or `"landfill gas"`. Several are matched as "any of". See
#'   [cer_accu_methods()] for the titles.
#' @param status `"all"` (the default), `"active"`, `"completed"` or `"revoked"`. The
#'   register marks revoked projects. This package calls the others completed once their
#'   crediting period has ended, and active before that.
#'
#' @return A data frame with one row per project (see [print.cer_tbl()]). The columns
#'   are the register's own, in lower case with underscores, plus:
#'   * `method_name`: the method's name without its legal wrapping;
#'   * `status`: see above;
#'   * `accus_relinquished`: ACCUs handed back, adding the two columns the register
#'     gives for Kyoto and non-Kyoto units.
#'
#'   All ACCUs issued are in `accus_total_units_issued`.
#'
#' @source Clean Energy Regulator, ACCU project and contract register,
#'   <https://cer.gov.au/markets/reports-and-data/accu-project-and-contract-register>.
#'   Licensed under CC BY 4.0. The scheme is set up by the *Carbon Credits (Carbon
#'   Farming Initiative) Act 2011*.
#' @family carbon credits
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try({
#'   fires <- cer_accu_projects(state = "NT", method = "savanna")
#'   sum(fires$accus_total_units_issued)
#' })
#' options(op)
#' }
cer_accu_projects <- function(state = NULL, method = NULL, status = c("all", "active", "completed", "revoked")) {
  state <- cer_state_code(state)
  method <- cer_patterns(method, "method")
  status <- cer_choice(status, c("all", "active", "completed", "revoked"), "status")
  file <- cer_file(ACCU_REGISTER, "the ACCU project register", header = "^Project ID$")
  df <- accu_register(cer_read(file, header = "^Project ID$"))
  known <- accu_methods_table()$title
  for (m in method) {
    if (!any(cer_contains(c(df$method, known), m))) {
      cli::cli_abort(c("No ACCU method has {.val {m}} in its title.",
                       "i" = "{.run cer::cer_accu_methods()} lists them."), call = NULL)
    }
  }
  keep <- cer_contains(df$method, method) & cer_contains(df$project_location, unname(CER_STATES[state]))
  if (status != "all") keep <- keep & df$status == status
  new_cer_tbl(df[keep, , drop = FALSE], file, "ACCU Scheme project register")
}

# Convert numbers and dates, and add `method_name`, `status` and `accus_relinquished`.
accu_register <- function(df) {
  need <- function(column) cer_need(df, column, "the ACCU project register")
  need("project_id")
  need("project_location")
  units <- grep("units_issued_in_financial_year", names(df), value = TRUE)
  handed_back <- c("total_number_of_kaccus_units_relinquished", "total_number_of_nkaccus_units_relinquished")
  for (column in c("accus_total_units_issued", "kaccus_total_units_issued", "nkaccus_total_units_issued", units,
                   handed_back, "nominated_permanence_period_if_applicable")) {
    df[[column]] <- cer_number(need(column), column)
  }
  for (column in c("date_project_registered", "crediting_period_start_date", "crediting_period_end_date")) {
    df[[column]] <- cer_date(need(column), column)
  }

  # A method newer than the package's table still gets a name.
  known <- accu_methods_table()
  row <- accu_method_row(need("method"), need("method_url"), known)
  df$method_name <- ifelse(is.na(row), accu_method_name(df$method), known$method[row])
  revoked <- tolower(need("project_revoked")) %in% "yes"
  ended <- !is.na(df$crediting_period_end_date) & df$crediting_period_end_date < Sys.Date()
  df$status <- ifelse(revoked, "revoked", ifelse(ended, "completed", "active"))
  df$accus_relinquished <- df[[handed_back[1L]]] + df[[handed_back[2L]]]
  df
}

#' Methods of the carbon credit scheme
#'
#' Every method made for the ACCU Scheme and the Carbon Farming Initiative before it,
#' with the dates it was in force. A method is a law that says how a kind of project
#' stores carbon or avoids emissions, and how that is measured. New projects can only be
#' registered under a method that is in force. A project that began its crediting period
#' before its method ended can carry on to the end of that period.
#'
#' The table comes with the package. It was built from the Federal Register of
#' Legislation on the date shown when it is printed.
#'
#' @param in_force `TRUE` for methods in force on that date, `FALSE` for ended ones,
#'   `NULL` (the default) for both.
#'
#' @return A data frame with one row per method (see [print.cer_tbl()]):
#'   * `method`: its name without the legal wrapping;
#'   * `year`: the year in its title. A method can have several versions;
#'   * `version`: the number in its title, such as `"1.1"`, if it has one. Some early
#'     methods were remade within a year;
#'   * `method_type`: the Regulator's grouping, such as `"Vegetation"`, as given in its
#'     project register. For an unused method it is the group of other versions with the
#'     same name, and missing if there are none;
#'   * `in_force`, `commenced`, `ended`: from the Federal Register. Many early methods
#'     were backdated, most of them to 1 July 2010, so `commenced` can be before the year
#'     in the title. `ended` is the first day on which the register shows the method as
#'     repealed;
#'   * `instrument`: its number on the Federal Register, and `title`, its full title there;
#'   * `source_url`: the address of the law.
#' @source Based on content from the Federal Register of Legislation, licensed under
#'   CC BY 4.0. For the latest information on Australian Government legislation go to
#'   <https://www.legislation.gov.au>.
#' @family carbon credits
#' @export
#' @examples
#' m <- cer_accu_methods(in_force = TRUE)
#' m[c("method", "year", "method_type", "commenced")]
cer_accu_methods <- function(in_force = NULL) {
  if (!is.null(in_force) && !isTRUE(in_force) && !isFALSE(in_force)) {
    cli::cli_abort("{.arg in_force} must be TRUE, FALSE or NULL.", call = NULL)
  }
  df <- accu_methods_table()
  if (!is.null(in_force)) df <- df[df$in_force == in_force, , drop = FALSE]
  bundled_tbl(df, "accu_methods.csv")
}

accu_methods_table <- function() {
  df <- bundled_read("accu_methods.csv")
  df$year <- as.integer(df$year)
  df$in_force <- df$in_force == "TRUE"
  df$commenced <- as.Date(df$commenced)
  df$ended <- as.Date(df$ended)
  df
}

# The row of the table for each project. The CER words one title differently from the
# law, so the link to the law is used where the title is not known.
accu_method_row <- function(titles, urls, known) {
  row <- match(tolower(accu_plain_title(titles)), tolower(accu_plain_title(known$title)))
  by_link <- match(sub("^.*/(F[0-9]{4}L[0-9]+).*$", "\\1", urls), known$instrument)
  ifelse(is.na(row), by_link, row)
}

# A method's name without its legal wrapping:
#   "Carbon Credits (Carbon Farming Initiative-Landfill Gas) Methodology
#    Determination 2015 (Compilation No. 1)"  gives "Landfill Gas".
accu_method_name <- function(title) {
  x <- accu_plain_title(title)
  x <- sub("^Carbon (Credits|Farming) \\((Carbon Farming Initiative)?", "", x)
  x <- sub("\\) *Methodology Determination [0-9]{4}$", "", x)
  x <- sub("^[) (-]+", "", x)
  trimws(sub("[- ]+[0-9]\\.[0-9]$", "", x))
}

# One spelling of a title. The two registers use different dashes, and the CER's adds
# the number of the compilation.
accu_plain_title <- function(title) {
  x <- gsub("[\u2010-\u2015\u2212]", "-", title)
  x <- sub(" *\\(Compilation No\\. *[0-9]+\\) *$", "", x)
  trimws(gsub("[[:space:]]+", " ", gsub(" *- *", "-", x)))
}
