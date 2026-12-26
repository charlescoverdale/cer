# ACCU Scheme methods. The table is built from the Federal Register of
# Legislation and the CER's register by data-raw/build_accu_methods.R.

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

# Some early methods were remade in the same year as "1.1" and "1.2".
accu_method_version <- function(title) {
  x <- accu_plain_title(title)
  found <- regmatches(x, regexec("[- ]([0-9]\\.[0-9])\\) *Methodology Determination", x))
  vapply(found, function(m) if (length(m) == 2L) m[2L] else NA_character_, "")
}

# One spelling of a title. The two registers use different dashes, and the
# CER's adds the number of the compilation.
accu_plain_title <- function(title) {
  x <- gsub("[\u2010-\u2015\u2212]", "-", title)
  x <- sub(" *\\(Compilation No\\. *[0-9]+\\) *$", "", x)
  trimws(gsub("[[:space:]]+", " ", gsub(" *- *", "-", x)))
}

accu_methods_table <- function() {
  df <- bundled_read("accu_methods.csv")
  df$year <- as.integer(df$year)
  df$in_force <- df$in_force == "TRUE"
  df$commenced <- as.Date(df$commenced)
  df$ended <- as.Date(df$ended)
  df
}

# The row of the table for each project. The CER words one title differently
# from the law, so the link to the law is used where the title is not known.
accu_method_row <- function(titles, urls, known) {
  row <- match(tolower(accu_plain_title(titles)), tolower(accu_plain_title(known$title)))
  if (is.null(urls)) return(row)
  by_link <- match(sub("^.*/(F[0-9]{4}L[0-9]+).*$", "\\1", urls), known$instrument)
  ifelse(is.na(row), by_link, row)
}

# For the register's methods: the short name, and the Review's recommendation.
# A method newer than the bundled table still gets a name.
accu_method_match <- function(titles, urls = NULL) {
  known <- accu_methods_table()
  i <- accu_method_row(titles, urls, known)
  method <- ifelse(is.na(i), accu_method_name(titles), known$method[i])
  data.frame(method = method,
             chubb_recommendation = accu_review(method, known$commenced[i])$recommendation)
}

# What the Independent Review examined. It reported in December 2022, so a
# later method is not covered even if it has the same name.
accu_review <- function(method, commenced) {
  before <- !is.na(commenced) & commenced < as.Date("2022-12-01")
  group <- rep(NA_character_, length(method))
  for (i in seq_len(nrow(CHUBB_REVIEW))) {
    group[before & grepl(CHUBB_REVIEW$pattern[i], method, ignore.case = TRUE)] <- CHUBB_REVIEW$method[i]
  }
  data.frame(group = group, recommendation = CHUBB_REVIEW$recommendation[match(group, CHUBB_REVIEW$method)])
}

# Chubb, Bennett, Gorring and Hatfield-Dodds (2022). The page is that of the
# section on the method, not of the summary.
CHUBB_REVIEW <- data.frame(
  method = c("Human-induced regeneration", "Avoided deforestation", "Landfill gas",
             "Carbon capture and storage"),
  recommendation = c(8L, 9L, 10L, NA),
  finding = c(
    "Sound: it meets the Offsets Integrity Standards. Projects should be shown to conform to the method's intent before more ACCUs are issued.",
    "No new projects should be registered under the method. New methods to keep native vegetation should be considered.",
    "Baselines of new projects, and of extended crediting periods, should slope upwards.",
    "No recommendation."
  ),
  page = c(20L, 24L, 24L, 25L),
  pattern = c("^Human-Induced Regeneration", "^Avoided Deforestation", "Landfill Gas",
              "^Carbon Capture and Storage")
)

#' Methods of the ACCU Scheme
#'
#' Every method made for the ACCU Scheme and the Carbon Farming Initiative
#' before it, with the dates it was in force. A method is a law: a project can
#' only be registered under one that is in force, but a project registered
#' earlier can go on earning ACCUs after its method has ended.
#'
#' The table comes with the package. It was built from the Federal Register of
#' Legislation on the date shown when it is printed.
#'
#' @param in_force `TRUE` for methods in force, `FALSE` for ended ones, `NULL`
#'   (the default) for both.
#'
#' @return A [cer_tbl][print.cer_tbl] with one row per method:
#'   * `method`: its name without the legal wrapping;
#'   * `year`: the year in its title. A method can have several versions;
#'   * `version`: the number in its title, such as `"1.1"`, if it has one. Some
#'     early methods were remade within a year;
#'   * `method_type`: the Regulator's grouping, such as `"Vegetation"`. Missing
#'     if no project has used the method;
#'   * `in_force`, `commenced`, `ended`: from the Federal Register. The early
#'     methods were backdated, to 1 July 2010 in most cases, so `commenced` can
#'     be before the year in the title;
#'   * `instrument`: its number on the Federal Register, and `title`, its full
#'     title there;
#'   * `source_url`: the address of the law.
#' @source Federal Register of Legislation, <https://www.legislation.gov.au/>.
#' @family accu
#' @export
#' @examples
#' m <- cer_accu_methods(in_force = TRUE)
#' m[c("method", "year", "method_type", "commenced")]
cer_accu_methods <- function(in_force = NULL) {
  if (!is.null(in_force) && !(is.logical(in_force) && length(in_force) == 1L && !is.na(in_force))) {
    cli::cli_abort("{.arg in_force} must be TRUE, FALSE or NULL.", call = NULL)
  }
  df <- accu_methods_table()
  if (!is.null(in_force)) df <- df[df$in_force == in_force, , drop = FALSE]
  bundled_tbl(df, "accu_methods.csv")
}

#' Address of the law behind an ACCU method
#'
#' The page on the Federal Register of Legislation for a method's newest
#' version, or the version of a given year.
#'
#' @param method The method's name, or enough of it to pick out one, as listed
#'   by [cer_accu_methods()]. `"HIR"` and `"CCS"` also work, for human-induced
#'   regeneration and carbon capture and storage.
#' @param year The year in the method's title, or `NULL` for the newest
#'   version, preferring one that is in force.
#'
#' @return The address, as text.
#' @family accu
#' @export
#' @examples
#' cer_method_determination("HIR")
#' cer_method_determination("Plantation Forestry")
#' cer_method_determination("Plantation Forestry", year = 2017)
cer_method_determination <- function(method, year = NULL) {
  if (!is.character(method) || length(method) != 1L || is.na(method) || !nzchar(method)) {
    cli::cli_abort("{.arg method} must be the name of one method.", call = NULL)
  }
  df <- accu_methods_table()
  look <- switch(toupper(method), HIR = "Human-Induced Regeneration", CCS = "Carbon Capture and Storage", method)
  hit <- df[tolower(df$method) == tolower(look), , drop = FALSE]
  if (nrow(hit) == 0L) hit <- df[grepl(tolower(look), tolower(df$method), fixed = TRUE), , drop = FALSE]
  if (nrow(hit) == 0L) {
    cli::cli_abort(c("No ACCU method is called {.val {method}}.",
                     "i" = "{.run cer::cer_accu_methods()} lists them."), call = NULL)
  }
  if (!is.null(year)) {
    years <- sort(unique(hit$year))
    hit <- hit[hit$year %in% year, , drop = FALSE]
    if (nrow(hit) == 0L) {
      cli::cli_abort("The method has versions of {.val {years}}, not {.val {year}}.", call = NULL)
    }
  }
  if (length(unique(hit$method)) > 1L) {
    cli::cli_abort(c("{.val {method}} matches several methods. Which one?",
                     stats::setNames(unique(hit$method), rep("*", length(unique(hit$method))))), call = NULL)
  }
  version <- ifelse(is.na(hit$version), "", hit$version)
  hit$source_url[order(!hit$in_force, -hit$year, -as.numeric(hit$commenced), -xtfrm(version))[1L]]
}

#' What the Independent Review said about ACCU methods
#'
#' The Independent Review of Australian Carbon Credit Units, chaired by Ian
#' Chubb, looked at four methods in 2022. This gives its finding on each, and
#' the page of its final report.
#'
#' The Review did not rank methods and said nothing about the rest of them, so
#' neither does this package. Earlier versions sorted all methods into tiers
#' ("high", "standard", "contested") and attributed some of that to the Review.
#' It was the package's own opinion, and has been removed.
#'
#' Human-induced regeneration is still argued over in the literature. Macintosh
#' et al. (2024) analysed 182 projects and found limited evidence of
#' regeneration in the areas credited. Moore et al. (2025) say that the national
#' datasets they used underestimate the recovery, and Macintosh et al. (2025)
#' reply.
#'
#' @param tier,status No longer used. They stop with an explanation.
#'
#' @return A data frame with columns `method`, `recommendation` (its number in
#'   the report, missing if there was none), `finding` (in this package's words)
#'   and `page`.
#'
#' @references
#' Chubb, I., Bennett, A., Gorring, A. and Hatfield-Dodds, S. (2022).
#'   \emph{Independent Review of ACCUs: Final Report}. Department of Climate
#'   Change, Energy, the Environment and Water, Canberra.
#'   <https://www.dcceew.gov.au/climate-change/emissions-reduction/independent-review-accus>
#'
#' Macintosh, A., Butler, D. W., Larraondo, P. et al. (2024). Australian
#'   human-induced native forest regeneration carbon offset projects have
#'   limited impact on changes in woody vegetation cover and carbon removals.
#'   \emph{Communications Earth & Environment}, 5, 149.
#'   \doi{10.1038/s43247-024-01313-x}
#'
#' Moore, T. R., O'Reilly-Nugent, A., Clarke, K. D. and Waters, C. (2025).
#'   National-scale datasets underestimate vegetation recovery in Australian
#'   human-induced native forest regeneration carbon sequestration projects.
#'   \emph{Communications Earth & Environment}, 6, 802.
#'   \doi{10.1038/s43247-025-02725-z}
#'
#' Macintosh, A., Evans, M., Butler, D. W. et al. (2025). Reply to:
#'   National-scale datasets underestimate vegetation recovery in Australian
#'   human-induced native forest regeneration carbon sequestration projects.
#'   \emph{Communications Earth & Environment}, 6, 803.
#'   \doi{10.1038/s43247-025-02726-y}
#'
#' @seealso [cer_accu_aggregate()], which splits ACCUs issued by these methods.
#' @family accu
#' @export
#' @examples
#' cer_method_integrity()
cer_method_integrity <- function(tier = NULL, status = NULL) {
  if (!is.null(tier) || !is.null(status)) {
    cli::cli_abort(c(
      "{.arg tier} and {.arg status} have been removed.",
      "i" = "The tiers were this package's own opinion, not the Independent Review's.",
      "i" = "For methods in force, use {.code cer_accu_methods(in_force = TRUE)}."
    ), call = NULL)
  }
  CHUBB_REVIEW[c("method", "recommendation", "finding", "page")]
}

#' Split ACCUs by the methods the Independent Review examined
#'
#' Adds up projects and ACCUs for the four methods the Independent Review
#' looked at, and for all others together. Useful because human-induced
#' regeneration alone is a large part of the total.
#'
#' @param x Projects from [cer_accu_projects()] or [cer_accu_issuances()].
#' @param value_col The column to add up. By default
#'   `"accus_total_units_issued"`.
#' @param warn_contested_pct No longer used.
#'
#' @return A data frame with `method_group`, `projects`, the total of
#'   `value_col` (named with `_sum` on the end) and `share_pct`, largest first.
#' @family accu
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try(cer_accu_aggregate(cer_accu_projects()))
#' options(op)
#' }
cer_accu_aggregate <- function(x, value_col = "accus_total_units_issued", warn_contested_pct = NULL) {
  if (!is.data.frame(x) || !"method_name" %in% names(x)) {
    cli::cli_abort("{.arg x} must be projects from {.fn cer_accu_projects} or {.fn cer_accu_issuances}.",
                   call = NULL)
  }
  if (!is.null(warn_contested_pct)) {
    cli::cli_warn("{.arg warn_contested_pct} is no longer used. See {.help cer::cer_method_integrity}.")
  }
  if (!is.character(value_col) || length(value_col) != 1L || !value_col %in% names(x) ||
      !is.numeric(x[[value_col]])) {
    cli::cli_abort("{.arg value_col} must be the name of a column of numbers in {.arg x}.", call = NULL)
  }
  known <- accu_methods_table()
  # Versions of a method share its name. The newest decides whether it is
  # later than the Review, but only a title tells versions apart.
  title <- if ("method" %in% names(x)) x$method else NULL
  commenced <- if (is.null(title)) {
    first <- tapply(as.numeric(known$commenced), known$method, min)
    as.Date(unname(first[x$method_name]), origin = "1970-01-01")
  } else {
    known$commenced[accu_method_row(title, x$method_url, known)]
  }
  group <- accu_review(x$method_name, commenced)$group
  group[is.na(group)] <- "All other methods"
  total <- tapply(x[[value_col]], group, sum, na.rm = TRUE)
  out <- data.frame(method_group = as.character(names(total)), projects = as.integer(table(group)[names(total)]),
                    value = as.numeric(total))
  out$share_pct <- 100 * out$value / sum(out$value)
  out$share_pct[!is.finite(out$share_pct)] <- NA
  names(out)[3L] <- paste0(value_col, "_sum")
  out <- out[order(-out[[3L]], out$method_group), , drop = FALSE]
  rownames(out) <- NULL
  out
}
