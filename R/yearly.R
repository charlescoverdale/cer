# Files the CER publishes once a year: NGER and Safeguard data.
#
# Each year has its own page, and the file is a link on it. The names of pages
# and files differ between years, so both are looked up rather than built.

NGER_PAGES <- paste0(CER_REPORTS, "/nger-reporting-data-and-registers")
SAFEGUARD_PAGES <- paste0(CER_REPORTS, "/safeguard-data")

# What each series is called on the CER's site. `%s` stands for "2024-25".
YEARLY <- list(
  corporate = list(
    first = 2009L, what = "NGER corporate data",
    index = NGER_PAGES, link = "corporate-emissions-and-energy-data-%s",
    # The page also has files on market-based emissions and on companies that
    # report for others. The 2015-16 file is called "...-2015-160-csv".
    file = "^greenhouse-and-energy-information-(registered-corporation-)?%s(0?-(csv|xlsx)|-0)?$"
  ),
  market = list(
    first = 2024L, what = "NGER market-based scope 2 data",
    index = NGER_PAGES, link = "corporate-emissions-and-energy-data-%s",
    file = "^market-based-scope-2-emissions-information-registered-corporation-%s(-0)?$"
  ),
  electricity = list(
    first = 2013L, what = "NGER electricity sector data",
    index = NGER_PAGES, link = "electricity-sector-emissions-and-generation-data-%s",
    file = "^greenhouse-and-energy-information-designated-generation-facilit(y|ies)-%s(-0)?$"
  ),
  safeguard = list(
    first = 2017L, what = "Safeguard facility data",
    index = SAFEGUARD_PAGES,
    link = "(%s-baselines-and-emissions-data|safeguard-facility-(covered|reported)-emissions(-data)?-%s)",
    file = "^(safeguard-facilit(y|ies)-data-%s|(%s-)?baselines-and-emissions-table(-%s)?)(-0|-excel|-csv)?$"
  )
)

# The years for which the CER links a page, newest first.
yearly_pages <- function(series) {
  s <- YEARLY[[series]]
  index <- cer_page(s$index)
  if (index$status != "ok") {
    cli::cli_abort(c("Could not look up {s$what}.", "x" = "{index$reason}"),
                   class = c("cer_failed", "cer_download_error"), call = NULL)
  }
  found <- regmatches(index$html, gregexpr("href=\"[^\"#?]+\"", index$html))[[1L]]
  found <- unique(gsub("^href=\"|\"$", "", found))
  found <- grep(paste0("/", gsub("%s", "20[0-9]{2}-[0-9]{2}", s$link, fixed = TRUE), "/?$"), found, value = TRUE)
  fy <- regmatches(found, regexpr("20[0-9]{2}-[0-9]{2}", found))
  out <- data.frame(year = as.integer(substr(fy, 1L, 4L)) + 1L,
                    url = ifelse(startsWith(found, "/"), paste0(CER_BASE_URL, found), found))
  out[order(-out$year), , drop = FALSE]
}

# The file for one year, or for the newest year if `year` is NULL. Workbooks
# are preferred to text files: the text versions are saved by hand from the
# workbooks, and some have cells run together (electricity, 2013-14).
yearly_file <- function(series, year = NULL) {
  s <- YEARLY[[series]]
  if (!is.null(year)) year <- cer_year(year, s$first)
  pages <- yearly_pages(series)
  if (nrow(pages) == 0L) {
    cli::cli_abort(c("Could not find {s$what} on the CER's website, which may have changed.",
                     "i" = "Look at {.url {s$index}}.",
                     "i" = "If the data are there, please report it at {.url https://github.com/charlescoverdale/cer/issues}."),
                   class = c("cer_missing", "cer_download_error"), call = NULL)
  }
  # A year's page can go up before its file.
  try_years <- if (is.null(year)) utils::head(pages$year, 2L) else year
  for (y in try_years) {
    for (url in pages$url[pages$year == y]) {
      page <- cer_page(url)
      if (page$status == "failed") {
        cli::cli_abort(c("Could not look up {s$what} for {cer_fy(y)}.", "x" = "{page$reason}"),
                       class = c("cer_failed", "cer_download_error"), call = NULL)
      }
      if (page$status == "missing") next
      links <- cer_document_links(page$html, gsub("%s", cer_fy(y), s$file, fixed = TRUE))
      if (length(links) > 0L) return(yearly_download(links, s$what, y))
    }
  }
  have <- sort(pages$year[pages$year >= s$first])
  cli::cli_abort(c(
    "The CER has no {s$what} for {if (is.null(year)) 'recent years' else cer_fy(year)}.",
    "i" = "It lists {cer_fy(have[1L])} to {cer_fy(have[length(have)])}."
  ), class = c("cer_missing", "cer_download_error"), call = NULL)
}

# Each year has up to two versions of a file and their names do not say which
# is the workbook, so ask for both and look.
yearly_download <- function(links, what, year) {
  title <- paste(what, "for", cer_fy(year))
  first <- NULL
  for (url in links) {
    file <- cer_file(url, title)
    file$year <- year
    if (cer_kind(readBin(file$path, "raw", 512L)) == "xlsx") return(file)
    if (is.null(first)) first <- file
  }
  first
}

# Rename columns to one set of names. `spec` is a named vector: the name to
# use, and a pattern for the names the CER has given it. A column that matches
# nothing is reported, not dropped, so that a new one is noticed.
cer_standard <- function(df, spec, what, required) {
  used <- character(0)
  out <- list()
  for (name in names(spec)) {
    hit <- setdiff(grep(spec[[name]], names(df), value = TRUE), used)
    if (length(hit) > 1L) {
      cli::cli_abort("{what} has more than one column that could be {.field {name}}: {.val {hit}}.",
                     class = "cer_layout_error", call = NULL)
    }
    if (length(hit) == 0L && name %in% required) {
      cli::cli_abort(c("{what} has no column for {.field {name}}, so this version of cer cannot read it.",
                       "i" = "Please report it at {.url https://github.com/charlescoverdale/cer/issues}."),
                     class = "cer_layout_error", call = NULL)
    }
    out[[name]] <- if (length(hit) == 1L) df[[hit]] else rep(NA_character_, nrow(df))
    used <- c(used, hit)
  }
  extra <- setdiff(names(df), used)
  extra <- extra[!vapply(df[extra], function(x) all(is.na(x)), NA)]
  if (length(extra) > 0L) {
    cli::cli_warn("{what} has {length(extra)} column{?s} this version of cer does not know, kept at the end: {.field {extra}}.")
  }
  cbind(as.data.frame(out), df[extra])
}
