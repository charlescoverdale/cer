test_that("the headline totals are those of the report", {
  # Read in the workbook for the September quarter of 2026
  r <- cer_qcmr_reference("2026q3")
  value <- function(m) r$value[r$measure == m]
  expect_equal(value("accu_issuances"), 8243260)
  expect_equal(value("accu_cumulative_issuances"), 199918137)
  expect_equal(value("accu_projects_registered"), 63)
  expect_equal(value("lgc_validations"), 15323186)
  expect_equal(value("sres_solar_installations"), 90042)
  expect_match(r$note[r$measure == "accu_projects_registered"], "revoked")
  # No row where the report has a dash
  smc <- cer_qcmr_reference(measure = "safeguard_smc_surrenders")
  expect_equal(smc$quarter[1L], "2025-Q1")
})

test_that("a cumulative series is the sum of its quarters", {
  all <- cer_qcmr_reference()
  for (m in c("issuances", "projects_registered")) {
    flow <- all$value[all$measure == paste0("accu_", m)]
    expect_equal(all$value[all$measure == paste0("accu_cumulative_", m)], cumsum(flow))
  }
  expect_false(anyDuplicated(as.data.frame(all)[c("quarter", "measure")]) > 0L)
})

test_that("a total is compared in the right direction", {
  expect_no_warning(r <- cer_reconcile(158.4e6, "2024-Q4", "accu_cumulative_issuances"))
  expect_equal(r$diff, 158.4e6 - 159125069)
  expect_equal(r$pct_diff, (158.4e6 - 159125069) / 159125069)
  expect_warning(cer_reconcile(200e6, "2024q4", "accu_cumulative_issuances"), "26% above")
  expect_warning(cer_reconcile(100e6, "2024-Q4", "accu_cumulative_issuances"), "37% below")
  expect_no_warning(cer_reconcile(200e6, "2024-Q4", "accu_cumulative_issuances", warn_pct = 0.3))
})

test_that("a headline total of zero does not divide", {
  expect_no_warning(r <- cer_reconcile(0, "2026-Q3", "safeguard_smc_surrenders"))
  expect_true(is.na(r$pct_diff))
  expect_warning(cer_reconcile(5, "2026-Q3", "safeguard_smc_surrenders"), "not zero")
})

test_that("tables are added up by a named column", {
  d <- data.frame(id = "a", x = c(1, 2, NA), y = 1:3)
  expect_message(expect_equal(cer:::reconcile_sum(d, "x"), 3), "Left out 1 missing value")
  expect_equal(cer:::reconcile_sum(d[c("id", "y")], NULL), 6)
  expect_error(cer:::reconcile_sum(d, NULL), "must be one of \"x\" and \"y\"")
  expect_error(cer:::reconcile_sum(d, "id"), "must be one of")
  expect_error(cer:::reconcile_sum(d["id"], NULL), "no column of numbers")
  expect_error(cer:::reconcile_sum(d[0, ], "x"), "no rows")
})

test_that("what is not in the report is an error that says what is", {
  expect_error(cer_reconcile(1, "2023-24", "accu_issuances"), "no quarter \"2023-24\"")
  expect_error(cer_reconcile(1, "2024-Q4", "price"), "no measure \"price\"")
  expect_error(cer_reconcile(1, "2020-Q3", "safeguard_smc_surrenders"), "runs from \"2025-Q1\"")
  expect_error(cer_reconcile(NA_real_, "2024-Q4", "accu_issuances"), "must be one number")
  expect_error(cer_reconcile(c(1, 2), "2024-Q4", "accu_issuances"), "must be one number")
  expect_error(cer_reconcile(1, "2024-Q4", "accu_issuances", warn_pct = -1), "share of zero or more")
  expect_error(cer_reconcile(1, c("2024-Q4", "2024-Q3"), "accu_issuances"), "one `quarter`")
})
