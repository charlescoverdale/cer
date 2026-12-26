test_that("the newest year with a file is used, and others are asked for by year", {
  asked <- local_site()
  s <- quiet(cer_safeguard_facilities())
  expect_equal(unique(s$financial_year), "2024-25")
  expect_true(any(grepl("2025-26-baselines", asked())))
  expect_equal(nrow(cer_safeguard_facilities("2024-25")), nrow(s))
  expect_error(cer_safeguard_facilities(2020), "no Safeguard facility data for 2019-20", class = "cer_missing")
  expect_error(cer_safeguard_facilities(2015), "from 2017")
})

test_that("the facility table is read as published", {
  local_site()
  s <- quiet(cer_safeguard_facilities(2025))
  one <- s[s$facility_name == "APLNG Facility", ]
  expect_equal(one$covered_emissions, 2206497)
  expect_equal(one$baseline_emissions_number, 2059639)
  expect_equal(one$erc, 0.902)
  expect_true(all(cer:::SAFEGUARD_TEXT %in% names(s)))
  expect_equal(unique(s$regime), "post_reform")
  # Whyalla and Yarwun have a trade-exposed baseline, the nitrates plant not
  expect_equal(s$teba_declared[match(c("Rio Tinto Yarwun", "Yarwun Nitrates"), s$facility_name)], c(TRUE, FALSE))
  expect_equal(sum(s$eligible_only), sum(grepl("58B", s$notes)))
  expect_gt(sum(s$eligible_only), 0L)
})

test_that("net emissions that do not follow from the other columns are reported", {
  local_site()
  s <- as.data.frame(quiet(cer_safeguard_facilities(2025)))
  expect_no_warning(cer:::safeguard_check(s, "x"))
  s$net_emissions_number <- s$covered_emissions * 2
  expect_warning(cer:::safeguard_check(s, "x"), "do not follow")
})

test_that("a trade-exposed baseline that the bundled list lacks is reported", {
  df <- data.frame(facility_name = c("New smelter", "Old mine"), erc = c(0.98, 0.902))
  expect_warning(cer:::safeguard_teba(df, 2025L), "New smelter")
  df$erc <- 0.902
  expect_no_warning(cer:::safeguard_teba(df, 2025L))
})

test_that("the default ERC follows section 31 of the Rule", {
  # 4.9 percentage points a year from 1 to 2029-30, then 3.285 to zero in 2049-50
  erc <- cer:::safeguard_default_erc(2023:2050)
  expect_equal(erc[1:7], 1 - 0.049 * 1:7)
  expect_equal(erc[8:27], pmax(0.657 - 0.03285 * 1:20, 0))
  expect_equal(erc[27:28], c(0, 0))
  expect_true(is.na(cer:::safeguard_default_erc(2022)))
})

test_that("a baseline trajectory is the default intensity times the ERC", {
  b <- cer_safeguard_industry_baselines()
  t <- cer_safeguard_baseline_trajectory("Electricity generation")
  expect_equal(t$financial_year[c(1, 8)], c("2023-24", "2030-31"))
  expect_equal(t$baseline, b$default_emissions_intensity[b$production_variable == "Electricity generation"] * t$decline_factor)
  expect_error(cer_safeguard_baseline_trajectory("Unobtainium"), "No product in Schedule 1")
  expect_error(cer_safeguard_baseline_trajectory("Electricity generation", 2020), "from 2023")
  expect_error(cer_safeguard_baseline_trajectory("Electricity generation", 2030, 2024), "in order")
})

test_that("the Schedule 1 table has the products the old one missed", {
  b <- cer_safeguard_industry_baselines()
  expect_equal(nrow(b), 93L)
  expect_false(anyNA(b$default_emissions_intensity))
  # Read in the Rule on 2026-12-26: sections 55 and 57 were missing before
  expect_equal(b$default_emissions_intensity[match(c("55", "57"), b$section)], c(1.04e-4, 0.539))
  expect_equal(cer_safeguard_baseline_trajectory("57")$default_emissions_intensity[1L], 0.539)
  # Two products have the same name, so a section number is needed
  expect_error(cer_safeguard_baseline_trajectory("Cubic-tonne-kilometres of non-bulk freight"), "Use a section number")
})

test_that("the list of trade-exposed facilities is in order", {
  f <- cer_safeguard_teba_facilities()
  expect_equal(nrow(f), 24L)
  expect_s3_class(f$start_date, "Date")
  expect_true(all(f$end_date > f$start_date))
})
