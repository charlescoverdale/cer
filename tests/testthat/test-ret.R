test_that("this year's power stations are joined to the earlier ones", {
  local_site()
  s <- quiet(cer_lgc_power_stations())
  expect_equal(nrow(s), 11L)
  expect_equal(sum(!is.na(s$approval_date)), 3L)
  expect_equal(s$installed_capacity[s$power_station_name == "Albany"], 21.6)
  expect_equal(s$accreditation_start_date[s$power_station_name == "Albany"], as.Date("2001-04-01"))
  expect_match(s$comment[s$power_station_name == "Bayswater Power Station"], "not counted")
  expect_equal(unique(cer_lgc_power_stations("solar")$fuel_source_s), "Solar")
  expect_equal(unique(cer_lgc_power_stations(state = "wa")$state), "WA")
  expect_warning(cer_lgc_power_stations("coal"), "No power station has")
})

test_that("a station in both lists is counted once, and a missing list is said to be missing", {
  past <- cer_doc("historical-accredited-power-stations-and-projects-0")
  new <- cer_doc("power-stations-and-projects-accredited")
  local_site(stats::setNames(list(readBin(fixture("stations_past.csv"), "raw", 1e6)), new))
  expect_equal(nrow(quiet(cer_lgc_power_stations())), 8L)
  local_site(stats::setNames(list(NULL), new))
  expect_warning(s <- quiet(cer_lgc_power_stations()), "accredited this year")
  expect_equal(nrow(s), 8L)
})

test_that("each technology comes from its own sheet", {
  local_site()
  total <- function(...) {
    d <- quiet(cer_sres_installations(..., by = "total"))
    sum(d[[ncol(d)]])
  }
  expect_equal(total("solar_pv"), 7 + 2 + 1083)
  expect_equal(total("swh"), 6 + 4085)
  expect_equal(total("heat_pump"), 37 + 263)
  expect_equal(total("battery"), 299)
  expect_equal(total("wind"), 1)
  expect_equal(total("hydro"), 0)
  expect_equal(names(quiet(cer_sres_installations("battery", measure = "capacity"))), c("postcode", "month", "capacity_kwh"))
  expect_equal(total("solar_pv", measure = "capacity"), 34.74 + 66.3 + 3383.37)
  expect_error(cer_sres_installations("swh", measure = "capacity"), "no capacity")
  expect_error(cer_sres_installations("coal"), "should be one of")
})

test_that("months and postcodes are right", {
  local_site()
  d <- quiet(cer_sres_installations("solar_pv", postcode = c(800, "3029")))
  expect_equal(unique(d$postcode), c("0800", "3029"))
  expect_equal(d$month[d$postcode == "3029"], as.Date(c("2026-10-01", "2026-11-01")))
  expect_equal(d$installations[d$postcode == "3029"], c(224, 95))
  expect_warning(cer_sres_installations("solar_pv", postcode = "9998"), "lists nothing of this kind")
  expect_error(cer_sres_installations(postcode = "20000"), "four digits")
})

test_that("a sheet whose months do not add up is reported", {
  sheet <- data.frame(small_unit_installation_postcode = c("2000", "3000"), jan_2011_installation_quantity = c("1", "2"),
                      total_installation_quantity = c("1", "9"))
  local_mocked_bindings(cer_read = function(...) sheet)
  local_mocked_bindings(excel_sheets = function(...) unname(cer:::SRES_SHEET), .package = "readxl")
  expect_warning(cer:::sres_sheet(list(path = "x"), "solar_pv", "x"), "do not add up.*1 postcode")
  names(sheet)[2L] <- "week_1"
  expect_error(cer:::sres_sheet(list(path = "x"), "solar_pv", "x"), "columns of x have changed", class = "cer_layout_error")
})
