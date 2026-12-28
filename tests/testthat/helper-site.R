# A stand-in for the Clean Energy Regulator's website. The files in fixtures/ are a few rows
# each of the real ones: see data-raw/test_fixtures.R.

quiet <- function(x) suppressMessages(x)
fixture <- function(name) readBin(testthat::test_path("fixtures", name), "raw", 1e6)
cer_doc <- function(slug) paste0("https://cer.gov.au/document/", slug)
cer_report <- function(path) paste0("https://cer.gov.au/markets/reports-and-data/", path)
page <- function(...) paste0("<!DOCTYPE html><html>", paste0("<a href=\"", c(...), "\">x</a>", collapse = "\n"), "</html>")
at <- function(url, body) stats::setNames(list(body), url)

REGISTER <- cer_doc("accu-scheme-project-register-0")
SAFEGUARD <- cer_report("safeguard-data")
NGER <- cer_report("annual-nger-data-publication")

site <- function() {
  here <- function(url) sub("https://cer.gov.au", "", url, fixed = TRUE)
  corporate <- function(fy) paste0(NGER, "/corporate-emissions-and-energy-data-", fy)
  electricity <- paste0(NGER, "/electricity-sector-emissions-and-generation-data-2024-25")
  safeguard <- function(fy) sprintf("%s/%s-baselines-and-emissions-data", SAFEGUARD, fy)
  c(
    at(REGISTER, fixture("register.csv")),
    at(cer_doc("sres-postcode-data-installations-2011-to-present-and-totals"), fixture("sres_installations.xlsx")),
    at(cer_doc("sres-postcode-data-capacity-2011-to-present-and-totals"), fixture("sres_capacity.xlsx")),
    at(NGER, page(here(corporate("2024-25")), here(corporate("2012-13")), here(electricity))),
    at(corporate("2024-25"), page("/document/market-based-scope-2-emissions-information-registered-corporation-2024-25",
                                  "/document/greenhouse-and-energy-information-registered-corporation-2024-25")),
    at(cer_doc("greenhouse-and-energy-information-registered-corporation-2024-25"), fixture("corporate_2025.xlsx")),
    at(corporate("2012-13"), page("/document/greenhouse-and-energy-information-registered-corporation-2012-13-0")),
    at(cer_doc("greenhouse-and-energy-information-registered-corporation-2012-13-0"), fixture("corporate_2013.xlsx")),
    at(electricity, page("/document/greenhouse-and-energy-information-designated-generation-facility-2024-25")),
    at(cer_doc("greenhouse-and-energy-information-designated-generation-facility-2024-25"), fixture("electricity_2025.xlsx")),
    # The page for 2025-26 is there, but its file is not
    at(SAFEGUARD, page(here(safeguard("2025-26")), here(safeguard("2024-25")))),
    at(safeguard("2025-26"), page("/document/some-other-document")),
    at(safeguard("2024-25"), page("/document/baselines-and-emissions-table-2024-25-0")),
    at(cer_doc("baselines-and-emissions-table-2024-25-0"), fixture("safeguard_2025.xlsx"))
  )
}

# Answer for the website for the length of a test, with an empty folder for downloads.
# `change` replaces or removes (NULL) addresses, and a number is sent as an error code.
# Returns a function that gives the addresses asked for so far.
local_site <- function(change = list(), env = parent.frame()) {
  withr::local_options(cer.cache_dir = withr::local_tempdir(.local_envir = env), .local_envir = env)
  serve(change, env)
}

# The same, keeping the folder: the website has changed since the last download.
serve <- function(change = list(), env = parent.frame()) {
  pages <- site()
  for (url in names(change)) pages[url] <- change[url]
  asked <- character(0)
  httr2::local_mocked_responses(function(req) {
    asked <<- c(asked, req$url)
    body <- pages[[req$url]]
    if (is.null(body)) return(httr2::response(404))
    if (is.numeric(body)) return(httr2::response(body))
    httr2::response(200, body = if (is.raw(body)) body else charToRaw(body))
  }, env = env)
  function() asked
}

# No connection at all.
unplug <- function(env = parent.frame()) {
  httr2::local_mocked_responses(function(req) stop("Could not resolve host: cer.gov.au"), env = env)
}

saved <- function() list.files(getOption("cer.cache_dir"), full.names = TRUE)
make_old <- function(days = 3) invisible(lapply(saved(), Sys.setFileTime, Sys.time() - days * 86400))
