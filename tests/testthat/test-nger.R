test_that("company data are read as published", {
  local_site()
  d <- quiet(cer_nger_corporate(2025))
  expect_equal(nrow(d), 5L)
  expect_equal(d$organisation_name[1L], "AGL ENERGY LIMITED")
  expect_equal(d$identifying_details[1L], "74115061375")
  expect_equal(d$total_scope_1_emissions_t_co2_e[1L], 30439497)
  expect_equal(d$net_energy_consumed_gj[1L], 233755617)
  expect_equal(quiet(cer_nger_corporate()), d)
})

test_that("2012-13 has the same columns, and its energy is net whatever the heading says", {
  local_site()
  new <- quiet(cer_nger_corporate(2025))
  d <- quiet(cer_nger_corporate("2012-13"))
  expect_equal(vapply(d, class, ""), vapply(new, class, ""))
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
  expect_false("C" %in% d$type)
  all <- quiet(cer_nger_electricity(2025, totals = TRUE))
  expect_equal(sum(all$type == "C"), 4L)
  expect_equal(sum(d$electricity_production_gj), sum(all$electricity_production_gj[all$type == "C"]))
  expect_false(any(grepl("Total", all$reporting_entity)))
  expect_error(cer_nger_electricity(2025, totals = NA), "`totals` must be TRUE or FALSE")
})

test_that("a power station that two partners report is marked the second time", {
  local_site()
  expect_message(d <- cer_nger_electricity(2025), "partner in a joint venture: \"Callide C Power Station\"")
  c <- d[d$facility_name == "Callide C Power Station", ]
  expect_equal(c$repeated, c(FALSE, TRUE))
  expect_equal(c$total_scope_1_emissions_t_co2_e, c(3699076, 3699076))
  expect_equal(sum(d$repeated), 1L)
  # Names can differ, and stations that produced nothing are not the same station
  df <- data.frame(type = c("F", "C", "F", "F", "F"), electricity_production_gj = c(5, 5, 5, 0, 0),
                   total_scope_1_emissions_t_co2_e = c(1, 1, 1, 0, 0), total_scope_2_emissions_t_co2_e = 0)
  expect_equal(cer:::nger_repeated(df), c(FALSE, FALSE, TRUE, FALSE, FALSE))
})

test_that("power stations are chosen by name", {
  local_site()
  d <- quiet(cer_nger_electricity(2025, facility = c("yatpool", "KOGAN")))
  expect_equal(nrow(d), 2L)
  expect_warning(none <- quiet(cer_nger_electricity(2025, "Hazelwood")), "\"Hazelwood\" in its name")
  expect_equal(nrow(none), 0L)
  expect_equal(vapply(none, class, ""), vapply(d, class, ""))
  expect_error(cer_nger_electricity(2025, facility = NA), "`facility` must be text")
})

test_that("a power station that goes missing is noticed", {
  local_site()
  text <- as.data.frame(quiet(cer_nger_electricity(2025, totals = TRUE)))
  text[] <- lapply(text, function(x) if (is.numeric(x)) ifelse(is.na(x), NA, format(x, trim = TRUE, digits = 15)) else x)
  expect_no_warning(cer:::nger_electricity_rows(text, "x"))
  gone <- text[text$facility_name != "Kogan Creek Power Station" | is.na(text$facility_name), ]
  expect_warning(expect_warning(cer:::nger_electricity_rows(gone, "x"), "electricity_production_gj"), "total_scope_1_emissions")
  text$type[1L] <- "Z"
  expect_error(cer:::nger_electricity_rows(text, "x"), "neither a power station", class = "cer_layout_error")
})
