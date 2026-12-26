# A stand-in for the Clean Energy Regulator's website. The files in fixtures/
# are a few rows each of the real ones: see data-raw/test_fixtures.R.

cer_doc <- function(slug) paste0("https://cer.gov.au/document/", slug)
cer_report <- function(path) paste0("https://cer.gov.au/markets/reports-and-data/", path)
fixture <- function(name) testthat::test_path("fixtures", name)
links <- function(...) paste0("<html>", paste0("<a href=\"", c(...), "\">x</a>", collapse = "\n"), "</html>")

ngr <- "nger-reporting-data-and-registers"
qcmr_page <- "quarterly-carbon-market-reports"
qcmr_report <- function(q) sprintf("%s/quarterly-carbon-market-report-%s", qcmr_page, q)

site_files <- function() {
  files <- list(
    "accu-scheme-project-register-0" = "register.csv",
    "carbon-abatement-contract-register-0" = "contracts.csv",
    "historical-accredited-power-stations-and-projects-0" = "stations_past.csv",
    "power-stations-and-projects-accredited" = "stations_new.csv",
    "sres-postcode-data-installations-2011-to-present-and-totals" = "sres_installations.xlsx",
    "sres-postcode-data-capacity-2011-to-present-and-totals" = "sres_capacity.xlsx",
    "greenhouse-and-energy-information-registered-corporation-2024-25" = "corporate_2025.xlsx",
    "greenhouse-and-energy-information-registered-corporation-2012-13-0" = "corporate_2013.xlsx",
    "market-based-scope-2-emissions-information-registered-corporation-2024-25" = "market_2025.xlsx",
    "greenhouse-and-energy-information-designated-generation-facility-2024-25" = "electricity_2025.xlsx",
    "baselines-and-emissions-table-2024-25-0" = "safeguard_2025.xlsx",
    "qcmr-data-workbook-september-quarter-2026" = "qcmr_2026q3.xlsx"
  )
  stats::setNames(lapply(files, function(f) readBin(fixture(f), "raw", 1e6)), cer_doc(names(files)))
}

site_pages <- function() {
  at <- function(path) paste0("/markets/reports-and-data/", path)
  corp <- function(fy) paste0(ngr, "/corporate-emissions-and-energy-data-", fy)
  elec <- function(fy) paste0(ngr, "/electricity-sector-emissions-and-generation-data-", fy)
  sg <- function(fy) sprintf("safeguard-data/%s-baselines-and-emissions-data", fy)
  pages <- list()
  pages[[ngr]] <- links(at(corp("2024-25")), at(corp("2012-13")), at(elec("2024-25")))
  pages[[corp("2024-25")]] <- links("/document/market-based-scope-2-emissions-information-registered-corporation-2024-25",
                                    "/document/greenhouse-and-energy-information-registered-corporation-2024-25")
  pages[[corp("2012-13")]] <- links("/document/greenhouse-and-energy-information-registered-corporation-2012-13-0")
  pages[[elec("2024-25")]] <- links("/document/greenhouse-and-energy-information-designated-generation-facility-2024-25")
  pages[["safeguard-data"]] <- links(at(sg("2025-26")), at(sg("2024-25")))
  pages[[sg("2025-26")]] <- links("/document/some-other-document")
  pages[[sg("2024-25")]] <- links("/document/baselines-and-emissions-table-2024-25-0")
  pages[[qcmr_page]] <- links(at(qcmr_report("june-quarter-2022")), at(qcmr_report("december-quarter-2026")),
                              at(qcmr_report("september-quarter-2026")), "/document/quarterly-carbon-market-report-march-quarter-2022")
  pages[[qcmr_report("december-quarter-2026")]] <- links("/document/q4-2026-qcmr-infographic")
  pages[[qcmr_report("september-quarter-2026")]] <- links("/document/q3-2026-qcmr-infographic",
                                                          "/document/qcmr-data-workbook-september-quarter-2026")
  pages[[qcmr_report("june-quarter-2022")]] <- links("/document/qcmr-june-quarter-2022-infographic")
  stats::setNames(pages, cer_report(names(pages)))
}

# Serve the stand-in for the length of a test, with an empty cache. `change`
# replaces or removes (NULL) addresses; a number is sent as an error code.
# Returns a function that gives the addresses asked for so far.
local_site <- function(change = list(), env = parent.frame()) {
  site <- c(site_files(), site_pages())
  for (url in names(change)) site[url] <- change[url]
  asked <- character(0)
  withr::local_options(cer.cache_dir = withr::local_tempdir(.local_envir = env), .local_envir = env)
  session <- cer:::.cer_env
  held <- mget(c("pages", "manifest", "snapshot_date"), envir = session)
  withr::defer(list2env(held, session), envir = env)
  session$pages <- list()
  session$manifest <- list()
  httr2::local_mocked_responses(function(req) {
    asked <<- c(asked, req$url)
    body <- site[[req$url]]
    if (is.null(body)) return(httr2::response(404))
    if (is.numeric(body)) return(httr2::response(body))
    httr2::response(200, body = if (is.raw(body)) body else charToRaw(body))
  }, env = env)
  function() asked
}
quiet <- function(x) suppressMessages(x)
