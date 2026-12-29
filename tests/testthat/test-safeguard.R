test_that("the newest year that has a file is used, and others by year", {
  asked <- local_site()
  expect_message(s <- cer_safeguard_facilities(), "page for 2025-26 but no data on it yet. This is 2024-25")
  expect_equal(unique(s$financial_year), "2024-25")
  expect_true(any(grepl("2025-26-baselines", asked())))
  expect_equal(quiet(cer_safeguard_facilities("2024-25")), s)
  expect_error(cer_safeguard_facilities(2026), "Could not find Safeguard facility data for 2025-26")
  expect_error(cer_safeguard_facilities(2020), "no Safeguard facility data for 2019-20.*It has 2024-25 to 2025-26")
  expect_error(cer_safeguard_facilities(2015), "from 2016-17")
})

test_that("the facility table is read as published", {
  local_site()
  s <- quiet(cer_safeguard_facilities(2025))
  one <- s[s$facility_name == "APLNG Facility", ]
  expect_equal(one$covered_emissions, 2206497)
  expect_equal(one$baseline_emissions_number, 2059639)
  expect_equal(one$net_position_number, one$net_emissions_number - one$baseline_emissions_number)
  expect_equal(one$erc, 0.902)
  expect_equal(unique(s$regime), "post_reform")
  # Yarwun alumina has a trade-exposed baseline, the nitrates plant not
  expect_equal(s$teba_declared[match(c("Rio Tinto Yarwun", "Yarwun Nitrates"), s$facility_name)], c(TRUE, FALSE))
  expect_equal(s$eligible_only, grepl("58B", s$notes))
  expect_gt(sum(s$eligible_only), 0L)
  # Columns that are not in this year's file are there, and missing
  expect_true(all(is.na(s$type_of_baseline)) && all(is.na(s$excess_emissions_start_date)))
  expect_s3_class(s$excess_emissions_start_date, "Date")
  expect_type(s$borrowing_adjustment_amount, "double")
})

test_that("net emissions that do not follow from the other columns are reported", {
  local_site()
  s <- as.data.frame(quiet(cer_safeguard_facilities(2025)))
  expect_no_warning(cer:::safeguard_check(s, "x"))
  s$net_emissions_number <- s$covered_emissions * 2
  expect_warning(cer:::safeguard_check(s, "x"), "do not follow")
})

test_that("a trade-exposed baseline that the package's list lacks is missing, not FALSE", {
  df <- data.frame(facility_name = c("New smelter", "Old mine", "rio tinto  yarwun"), erc = c(0.98, 0.902, 0.98))
  expect_warning(out <- cer:::safeguard_teba(df, 2025L), "New smelter")
  expect_equal(out, c(NA, FALSE, TRUE))
  expect_equal(cer:::safeguard_teba(df[2:3, ], 2025L), c(FALSE, TRUE))
})

test_that("facilities that the scheme does not cover are found by the note, or there is a warning", {
  notes <- c("The facility is an eligible facility under 58B.", "Eligible under section 58(B)", NA, "Something else")
  expect_equal(cer:::safeguard_eligible(notes, 2025L, "x"), c(TRUE, TRUE, FALSE, FALSE))
  expect_warning(out <- cer:::safeguard_eligible(notes[3:4], 2025L, "x"), "changed its words")
  expect_equal(out, c(FALSE, FALSE))
  expect_no_warning(cer:::safeguard_eligible(notes[3:4], 2023L, "x"))
})

test_that("the default ERC follows section 31 of the Rule", {
  # 4.9 percentage points a year to 2029-30, then 3.285 a year to zero in 2049-50
  erc <- cer:::safeguard_default_erc(2023:2050)
  expect_equal(erc[1:7], 1 - 0.049 * 1:7)
  expect_equal(erc[8:26], 0.657 - 0.03285 * 1:19)
  expect_equal(erc[27:28], c(0, 0))
})

test_that("a baseline trajectory is the default intensity times the ERC", {
  # Schedule 1, section 7: 1.94 t CO2-e per tonne of primary aluminium
  t <- cer_safeguard_baseline_trajectory("aluminium")
  expect_equal(t$financial_year, sprintf("%d-%02d", 2023:2030, 24:31))
  expect_equal(t$baseline, 1.94 * c(1 - 0.049 * 1:7, 0.657 - 0.03285))
  expect_equal(cer_safeguard_baseline_trajectory("7"), t)
  expect_error(cer_safeguard_baseline_trajectory("Unobtainium"), "No product in Schedule 1")
  expect_error(cer_safeguard_baseline_trajectory("alumin"), "Did you mean.*Aluminium")
  expect_error(cer_safeguard_baseline_trajectory(7), "`industry` must be")
  expect_error(cer_safeguard_baseline_trajectory("7", 2020), "from 2023")
  expect_error(cer_safeguard_baseline_trajectory("7", 2030, 2024), "in order")
  # Two products have the same name, so a section number is needed
  expect_error(cer_safeguard_baseline_trajectory("Cubic-tonne-kilometres of non-bulk freight"), "Use a section number")
})

test_that("the Schedule 1 table is whole", {
  b <- cer_safeguard_industry_baselines()
  expect_equal(nrow(b), 93L)
  expect_false(anyNA(b$default_emissions_intensity))
  expect_false(anyDuplicated(b$section) > 0L)
  # Read in the Rule on 28 December 2026
  expect_equal(b$default_emissions_intensity[match(c("55", "57"), b$section)], c(1.04e-4, 0.539))
})
