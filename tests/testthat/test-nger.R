test_that("company data are read as published", {
  local_site()
  d <- quiet(cer_nger_corporate(2025))
  expect_equal(nrow(d), 5L)
  agl <- d[1L, ]
  expect_equal(agl$organisation_name, "AGL ENERGY LIMITED")
  expect_equal(agl$identifying_details, "74115061375")
  expect_equal(agl$total_scope_1_emissions_t_co2_e, 30439497)
  expect_equal(agl$net_energy_consumed_gj, 233755617)
  expect_equal(quiet(cer_nger_corporate())$organisation_name, d$organisation_name)
})

test_that("2012-13 energy is net, whatever its heading says", {
  local_site()
  d <- quiet(cer_nger_corporate("2012-13"))
  expect_equal(d$net_energy_consumed_gj[1L], 1068450)
  expect_true(all(is.na(d$total_energy_consumed_gj)))
  # Figures can be withheld, and the note says why
  knauf <- d[d$organisation_name == "Knauf Australia Pty Ltd", ]
  expect_true(is.na(knauf$total_scope_1_emissions_t_co2_e))
  expect_match(knauf$important_notes, "withheld")
})

test_that("company totals are not counted as power stations", {
  local_site()
  d <- quiet(cer_nger_electricity(2025))
  expect_equal(nrow(d), 8L)
  all <- cer_nger_electricity(2025, totals = TRUE)
  expect_equal(sum(all$type == "C"), 2L)
  expect_equal(sum(d$electricity_production_gj), sum(all$electricity_production_gj[all$type == "C"]))
  expect_false(any(grepl("Grand", all$reporting_entity)))
  expect_equal(nrow(cer_nger_electricity(2025, facility = "yatpool")), 1L)
  expect_error(cer_nger_electricity(2025, totals = NA), "TRUE or FALSE")
})

test_that("a power station that goes missing is noticed", {
  local_site()
  all <- as.data.frame(quiet(cer_nger_electricity(2025, totals = TRUE)))
  as_text <- function(d) { d[] <- lapply(d, function(x) if (is.numeric(x)) ifelse(is.na(x), NA, format(x, scientific = FALSE, trim = TRUE, digits = 15)) else x); d }
  expect_no_warning(cer:::nger_electricity_rows(as_text(all), "x"))
  expect_warning(expect_warning(cer:::nger_electricity_rows(as_text(all[-5, ]), "x"), "electricity_production_gj"),
                 "total_scope_1_emissions")
  all$type[1L] <- "Z"
  expect_error(cer:::nger_electricity_rows(as_text(all), "x"), "neither a power station", class = "cer_layout_error")
})

test_that("each scope takes the column it says", {
  local_site()
  d <- quiet(cer_nger_corporate(2025))
  one <- d$total_scope_1_emissions_t_co2_e
  two <- d$total_scope_2_emissions_t_co2_e
  expect_equal(cer_nger_scope(d)$emissions_t_co2e, one + two)
  expect_equal(cer_nger_scope(d, "1")$emissions_t_co2e, one)
  expect_equal(cer_nger_scope(d, "2_location")$emissions_t_co2e, two)
  m <- quiet(cer_nger_scope(d, "2_market"))
  expect_equal(m$emissions_t_co2e, c(249493, NA, NA, NA, NA))
  expect_equal(m$market_based_coverage[1L], "No (93% of facilities)")
  expect_equal(nrow(m), nrow(d))
})

test_that("a scope that cannot be given is an error", {
  local_site()
  d <- quiet(cer_nger_corporate("2012-13"))
  expect_error(cer_nger_scope(d, "2_market"), "since 2023-24")
  expect_error(quiet(cer_nger_scope(cer_nger_electricity(2025), "2_market")), "for companies only")
  expect_error(cer_nger_scope(data.frame(x = 1)), "has no column")
  expect_error(cer_nger_scope(1), "must be a table")
  own <- data.frame(name = "a", emissions_t = 5)
  expect_equal(cer_nger_scope(own, "1", col_pattern = "^emissions")$scope, "1")
  expect_true(is.na(cer_nger_scope(own, col_pattern = "^emissions")$scope))
  expect_error(cer_nger_scope(own, col_pattern = "tonnes"), "not 0")
  expect_error(cer_nger_scope(own, col_pattern = "name"), "does not hold numbers")
})

test_that("removed functions say what to do instead", {
  expect_error(cer_nger_climate_active(1), "has been removed")
  expect_error(cer_international_comparator(), "carbondata")
})
