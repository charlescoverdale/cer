# Against the real site, with the Regulator's own totals. These need
# NOT_CRAN=true and a connection, and download about 30 MB, five files every ten
# seconds at most.
live <- function() {
  skip_on_cran()
  skip_if_offline("cer.gov.au")
}

test_that("the ACCU registers are read whole", {
  live()
  p <- quiet(cer_accu_projects())
  expect_gt(nrow(p), 3100)
  expect_false(anyDuplicated(p$project_id) > 0L)
  # Projects not revoked, against the Quarterly Carbon Market Report. The
  # register includes projects registered since the quarter ended.
  before <- p$status != "revoked" & p$date_project_registered <= as.Date("2026-09-30")
  expect_no_warning(cer_reconcile(sum(before), "2026-Q3", "accu_cumulative_projects_registered", warn_pct = 0.02))
  expect_gt(sum(p$accus_total_units_issued), 199918137)
  # The year columns make up the total
  year <- grepl("units_issued_in_financial_year", names(p))
  expect_equal(rowSums(as.data.frame(p)[year], na.rm = TRUE), p$accus_total_units_issued, ignore_attr = TRUE)
  k <- quiet(cer_accu_contracts())
  expect_gte(length(unique(k$auction_date)), 15L)
})

test_that("Safeguard years match the Regulator's own totals", {
  live()
  # The number of facilities and covered emissions for each year, as the CER
  # states them in its yearly summaries. A facility that changed hands during
  # the year has a row for each company.
  facilities <- function(s) length(unique(s$facility_name[!s$eligible_only]))
  s <- quiet(cer_safeguard_facilities(2025))
  expect_equal(facilities(s), 208L)
  expect_equal(sum(s$covered_emissions[!s$eligible_only]), 132805537)
  s <- quiet(cer_safeguard_facilities(2024))
  expect_equal(facilities(s), 219L)
  expect_equal(sum(s$covered_emissions[!s$eligible_only]), 135955156)
  expect_equal(sum(s$smcs_issued, na.rm = TRUE), 8308823)
  s <- quiet(cer_safeguard_facilities(2017))
  expect_equal(length(unique(s$facility_name)), 203L)
})

test_that("NGER years match the files, and power stations the grand total", {
  live()
  d <- quiet(cer_nger_corporate(2025))
  expect_equal(nrow(d), 398L)
  expect_equal(round(sum(d$total_scope_1_emissions_t_co2_e)), 294624539)
  expect_equal(nrow(quiet(cer_nger_corporate(2016))), 399L)
  m <- quiet(cer_nger_scope(d, "2_market"))
  expect_equal(sum(!is.na(m$emissions_t_co2e)), 34L)
  # The file's own grand total row, which the function leaves out
  e <- quiet(cer_nger_electricity(2025))
  expect_equal(sum(e$total_scope_1_emissions_t_co2_e, na.rm = TRUE), 135821941, tolerance = 0.03)
})

test_that("small-scale installations add up to more than the last published total", {
  live()
  # 4,624,076 rooftop solar systems and 620,004 batteries to 30 November 2026
  solar <- quiet(cer_sres_installations("solar_pv", by = "total"))
  expect_gte(sum(solar$installations), 4624076)
  expect_gte(sum(cer_sres_installations("battery", by = "total")$installations), 620004)
})

test_that("power stations of this year are there", {
  live()
  s <- quiet(cer_lgc_power_stations())
  expect_gt(nrow(s), 3600L)
  expect_false(anyDuplicated(s$accreditation_code) > 0L)
})

test_that("market report figures match the bundled totals", {
  live()
  x <- suppressWarnings(quiet(cer_qcmr("2026q3", "Figure 1.1")))
  r <- cer_qcmr_reference(measure = "accu_issuances")
  expect_equal(x$total[!is.na(x$total)], r$value[r$quarter <= "2026-Q3"])
  expect_gte(nrow(quiet(cer_qcmr("2023q4"))), 25L)
})

test_that("the laws are at their addresses", {
  live()
  title <- function(url) {
    html <- httr2::resp_body_string(httr2::req_perform(httr2::req_timeout(httr2::request(url), 60)))
    sub("(?s)^.*?<title>(.*?)</title>.*$", "\\1", html, perl = TRUE)
  }
  skip_if_offline("www.legislation.gov.au")
  expect_match(title(cer_legislative_instrument("F2024L01473")), "Reforestation by Environmental or Mallee Plantings")
  expect_match(title(cer_legislative_instrument("F2015L01637")), "Safeguard Mechanism")
})
