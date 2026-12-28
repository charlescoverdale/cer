# Against the real websites: one figure that will not change for each function that
# downloads, and a check that its newest data are not old. Run once a week by
# .github/workflows/live-data.yaml. By hand, about 25 requests and 20 MB:
#   LIVE_CHECKS=true Rscript -e 'testthat::test_local(".", filter = "live")'

live <- function() Sys.getenv("LIVE_CHECKS") == "true"
newest_year_ended <- function(d) as.Date(sprintf("%d-06-30", as.integer(substr(d$financial_year[1L], 1L, 4L)) + 1L))

test_that("the ACCU project register is there and is kept up to date", {
  skip_if(!live())
  p <- quiet(cer_accu_projects())
  expect_gte(nrow(p), 3144)
  expect_equal(p$project_name[p$project_id == "ERF157317"], "Rockhampton Landfill Gas Project")
  expect_equal(sum(p$kaccus_units_issued_in_financial_year_2015_16, na.rm = TRUE), 10578114, tolerance = 0.001)
  expect_gt(max(p$date_project_registered), Sys.Date() - 120)
})

test_that("Safeguard data give the Regulator's own totals", {
  skip_if(!live())
  # As stated on its page for the year: 203 facilities and 131.3 million tonnes
  s <- quiet(cer_safeguard_facilities(2017))
  expect_equal(length(unique(s$facility_name)), 203L)
  expect_equal(round(sum(s$covered_emissions) / 1e6, 1), 131.3)
  # Data for a year ending in June come out by the middle of the next April
  expect_gt(newest_year_ended(quiet(cer_safeguard_facilities())), Sys.Date() - 700)
})

test_that("company data for the first year are the same, and the newest are there", {
  skip_if(!live())
  d <- quiet(cer_nger_corporate(2009))
  expect_equal(nrow(d), 233L)
  expect_equal(sum(d$total_scope_1_emissions_t_co2_e), 345000673)
  # Out by the end of February
  expect_gt(newest_year_ended(quiet(cer_nger_corporate())), Sys.Date() - 650)
})

test_that("power stations give the Regulator's grand total once repeats are left out", {
  skip_if(!live())
  e <- quiet(cer_nger_electricity(2015))
  expect_equal(sum(e$total_scope_1_emissions_t_co2_e[!e$repeated]), 177983359)
  expect_gt(newest_year_ended(quiet(cer_nger_electricity())), Sys.Date() - 650)
})

test_that("small installations give the Regulator's total for 2015, and last month's are there", {
  skip_if(!live())
  s <- quiet(cer_sres_installations("solar_pv"))
  expect_equal(sum(s$installations[format(s$month, "%Y") == "2015"]), 141500, tolerance = 0.001)
  expect_gt(max(s$month), Sys.Date() - 90)
})

test_that("the tables in the package are up to date", {
  skip_if(!live())
  ask <- function(url) httr2::req_perform(httr2::req_retry(httr2::req_timeout(httr2::request(url), 60), max_tries = 3))
  # Methods in force. If this fails, run data-raw/build_accu_methods.R
  law <- httr2::resp_body_json(ask(paste0(
    "https://api.prod.legislation.gov.au/v1/titles?$top=400&$filter=",
    utils::URLencode("contains(name,'Methodology Determination') and contains(name,'Carbon')")
  )))$value
  in_force <- Filter(function(t) t$isPrincipal && t$status == "InForce" && grepl("Methodology Determination [0-9]{4}$", t$name), law)
  expect_setequal(vapply(in_force, function(t) t$id, ""), cer_accu_methods(TRUE)$instrument)
  # The Safeguard Rule. If this fails, run data-raw/safeguard_industry_baselines.R
  rule <- httr2::resp_body_string(ask("https://www.legislation.gov.au/F2015L01637/latest/text"))
  expect_match(rule, "F2015L01637/2024-08-31/", fixed = TRUE)
  # Trade-exposed facilities. If this fails, run data-raw/safeguard_teba_facilities.R
  csv <- httr2::resp_body_string(ask("https://cer.gov.au/document/trade-exposed-baseline-adjusted-table"))
  now <- utils::read.csv(text = csv, check.names = FALSE)
  expect_equal(now[["Facility name"]], cer:::bundled_read("safeguard_teba_facilities.csv")$facility_name)
})
