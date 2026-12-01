test_that("qcmr_url rejects malformed quarter strings", {
  skip_if_offline()
  expect_error(cer:::qcmr_url("2025"))
  expect_error(cer:::qcmr_url("2025q5"))
  expect_error(cer:::qcmr_url("Q4 2025"))
})

# Offline copy of the site's shape since late November 2026: the reports
# page links one page per quarter, and each quarter's page links its data
# workbook (alongside an infographic that also has "qcmr" in its slug).
qcmr_base <- "https://cer.gov.au/markets/reports-and-data/quarterly-carbon-market-reports"

qcmr_landing_html <- paste0(
  '<a href="/document/quarterly-carbon-market-report-december-quarter-2021">PDF</a>',
  '<a href="/markets/reports-and-data/quarterly-carbon-market-reports">All</a>',
  '<a href="/markets/reports-and-data/quarterly-carbon-market-reports/',
  'quarterly-carbon-market-report-june-quarter-2026">June 2026</a>',
  '<a href="/markets/reports-and-data/quarterly-carbon-market-reports/',
  'quarterly-carbon-market-report-june-quarter-2026/about-report">About</a>',
  '<a href="/markets/reports-and-data/quarterly-carbon-market-reports/',
  'quarterly-carbon-market-report-september-quarter-2026">September 2026</a>',
  '<a href="https://cer.gov.au/markets/reports-and-data/quarterly-carbon-market-reports/',
  'quarterly-carbon-market-report-december-quarter-2023">December 2023</a>',
  '<a href="/markets/reports-and-data/quarterly-carbon-market-reports/',
  'quarterly-carbon-market-report-september-quarter-2022">September 2022</a>'
)

qcmr_doc_links <- function(...) {
  paste0(sprintf('<a href="/document/%s">x</a>', c(...)), collapse = "")
}

qcmr_site <- function(sep_2026 = qcmr_doc_links(
                        "q3-2026-qcmr-infographic",
                        "qcmr-data-workbook-september-quarter-2026",
                        "quarterly-carbon-market-report-september-quarter-2026")) {
  page <- function(q) paste0(qcmr_base, "/quarterly-carbon-market-report-", q)
  pages <- list()
  pages[[qcmr_base]] <- qcmr_landing_html
  pages[[page("september-quarter-2026")]] <- sep_2026
  pages[[page("june-quarter-2026")]] <-
    qcmr_doc_links("qcmr-data-workbook-june-quarter-2026")
  pages[[page("december-quarter-2023")]] <-
    qcmr_doc_links("qcmr-data-workbook-december-quarter-2023")
  pages[[page("september-quarter-2022")]] <- qcmr_doc_links(
    "qcmr-september-quarter-2022-infographic",
    "qcmr-september-quarter-2022-data-highlights")
  function(url) if (url %in% names(pages)) pages[[url]] else NA_character_
}

test_that("qcmr_report_pages() lists quarter pages newest first", {
  pages <- qcmr_report_pages(qcmr_landing_html)
  expect_equal(pages$year, c("2026", "2026", "2023", "2022"))
  expect_equal(pages$month, c("september", "june", "december", "september"))
  expect_equal(
    pages$url[3],
    paste0(qcmr_base, "/quarterly-carbon-market-report-december-quarter-2023")
  )
  expect_equal(nrow(qcmr_report_pages("<p>no links</p>")), 0L)
})

test_that("qcmr_url('latest') follows the newest quarter page to its workbook", {
  expect_equal(
    qcmr_url("latest", fetch = qcmr_site()),
    "https://cer.gov.au/document/qcmr-data-workbook-september-quarter-2026"
  )
})

test_that("qcmr_url('latest') falls back a quarter when the workbook is not up yet", {
  fetch <- qcmr_site(sep_2026 = qcmr_doc_links("q3-2026-qcmr-infographic"))
  expect_equal(
    qcmr_url("latest", fetch = fetch),
    "https://cer.gov.au/document/qcmr-data-workbook-june-quarter-2026"
  )
})

test_that("qcmr_url() finds a named quarter on its own page, not its infographic", {
  fetch <- qcmr_site()
  expect_equal(
    qcmr_url("2023q4", fetch = fetch),
    "https://cer.gov.au/document/qcmr-data-workbook-december-quarter-2023"
  )
  expect_equal(
    qcmr_url("2022q3", fetch = fetch),
    "https://cer.gov.au/document/qcmr-september-quarter-2022-data-highlights"
  )
  expect_error(
    qcmr_url("2019q4", fetch = fetch),
    "No QCMR data workbook found for december quarter 2019"
  )
})

test_that("qcmr_url() still uses workbook links on the reports page itself", {
  landing <- qcmr_doc_links("qcmr-june-quarter-2026-infographic",
                            "qcmr-data-workbook-june-quarter-2026")
  fetch <- function(url) {
    if (identical(url, qcmr_base)) return(landing)
    stop("fetched a quarter page although the reports page had the link")
  }
  expect_equal(
    qcmr_url("latest", fetch = fetch),
    "https://cer.gov.au/document/qcmr-data-workbook-june-quarter-2026"
  )
  expect_equal(
    qcmr_url("2026q2", fetch = fetch),
    "https://cer.gov.au/document/qcmr-data-workbook-june-quarter-2026"
  )
})

test_that("qcmr_url() says when the reports page cannot be loaded", {
  expect_error(
    qcmr_url("latest", fetch = function(url) NA_character_),
    "Could not load the QCMR reports page"
  )
})

test_that("cer_qcmr live fetch", {
  skip_on_cran()
  skip_if_offline()
  skip_if(Sys.getenv("CER_LIVE_TESTS") != "true",
          "Live network tests disabled by default.")

  x <- cer_qcmr("latest")
  expect_s3_class(x, "cer_tbl")
  expect_gt(nrow(x), 0L)
  expect_match(qcmr_url("2025q4"), "qcmr-data-workbook-december-quarter-2025$")
})
