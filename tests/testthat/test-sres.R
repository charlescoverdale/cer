test_that("each technology comes from its own sheet", {
  local_site()
  total <- function(...) {
    d <- quiet(cer_sres_installations(..., by = "total"))
    sum(d[[3L]])
  }
  expect_equal(total("solar_pv"), 7 + 2 + 1083)
  expect_equal(total("swh"), 6 + 4085)
  expect_equal(total("heat_pump"), 37 + 263)
  expect_equal(total("battery"), 299)
  expect_equal(total("wind"), 1)
  expect_equal(total("hydro"), 0)
  expect_equal(total("solar_pv", measure = "capacity"), 34.74 + 66.3 + 3383.37)
  expect_named(quiet(cer_sres_installations("battery", measure = "capacity")), c("postcode", "month", "capacity_kwh"))
  expect_named(cer_sres_installations("wind", measure = "capacity"), c("postcode", "month", "capacity_kw"))
})

test_that("months and postcodes are right", {
  local_site()
  d <- quiet(cer_sres_installations(postcode = c(800, "3029")))
  expect_equal(unique(d$postcode), c("0800", "3029"))
  expect_equal(d$month[d$postcode == "3029"], as.Date(c("2026-10-01", "2026-11-01")))
  expect_equal(d$installations[d$postcode == "3029"], c(224, 95))
  expect_warning(none <- cer_sres_installations(postcode = "9998"), "nothing of this kind for postcode \"9998\"")
  expect_equal(vapply(none, class, ""), vapply(d, class, ""))
})

test_that("arguments that make no sense are named", {
  expect_error(cer_sres_installations("coal"), "`technology` must be one of")
  expect_error(cer_sres_installations(measure = 1), "`measure` must be one of")
  expect_error(cer_sres_installations(by = c("month", "month")), "`by` must be one of")
  expect_error(cer_sres_installations("swh", measure = "capacity"), "no capacity")
  for (bad in list("20000", "Sydney", NA, character(0))) {
    expect_error(cer_sres_installations(postcode = bad), "`postcode` must be postcodes of four digits")
  }
})

test_that("a sheet that has changed, or does not add up, is reported", {
  sheet <- data.frame(small_unit_installation_postcode = c("2000", "3000", "Total"),
                      jan_2011_installation_quantity = c("1", "2", "3"),
                      total_installation_quantity = c("1", "9", "10"))
  local_mocked_bindings(cer_read = function(...) sheet)
  local_mocked_bindings(excel_sheets = function(...) unname(cer:::SRES_SHEET), .package = "readxl")
  expect_warning(out <- cer:::sres_sheet(list(path = "x"), "solar_pv", "x"), "do not add up.*1 postcode")
  expect_equal(out$total, c(1, 9))
  # A postcode that is there twice is added up
  sheet$small_unit_installation_postcode[2L] <- "2000"
  sheet$total_installation_quantity[2L] <- "2"
  expect_equal(cer:::sres_sheet(list(path = "x"), "solar_pv", "x")$total, 3)
  names(sheet)[2L] <- "week_1"
  expect_error(cer:::sres_sheet(list(path = "x"), "solar_pv", "x"), "not a postcode, months and totals",
               class = "cer_layout_error")
  local_mocked_bindings(excel_sheets = function(...) "Sheet1", .package = "readxl")
  expect_error(cer:::sres_sheet(list(path = "x"), "solar_pv", "x"), "no such sheet", class = "cer_layout_error")
})
