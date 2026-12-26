test_that("the newest report that has a workbook is used", {
  asked <- local_site()
  x <- quiet(cer_qcmr())
  expect_match(attr(x, "cer_source"), "september-quarter-2026")
  expect_true(any(grepl("december-quarter-2026", asked())))
  expect_equal(nrow(x), 33L)
  expect_equal(x$title[x$figure == "Figure 1.1"], "Australian carbon credit units (ACCUs) issued by method type")
  expect_equal(x$section[x$figure == "Figure 2.1"], "Large-scale renewable electricity")
})

test_that("quarters can be written in several ways, and a missing one is explained", {
  local_site()
  for (q in c("2026q3", "2026-Q3", "2026 Q3")) expect_equal(nrow(quiet(cer_qcmr(q))), 33L)
  expect_error(cer_qcmr("2022q2"), "no workbook for the June quarter of 2022", class = "cer_missing")
  expect_error(cer_qcmr("2030q1"), "newest report is for the December quarter of 2026")
  for (bad in list("2026", "2026q5", "Q4 2025", 2026, NA, c("2026q1", "2026q2"))) {
    expect_error(cer_qcmr(bad), "must be \"latest\" or a quarter")
  }
})

test_that("a figure is a table of numbers", {
  local_site()
  x <- quiet(cer_qcmr("latest", "Figure 1.1"))
  expect_equal(names(x)[1:3], c("year", "quarter", "vegetation"))
  expect_true(all(vapply(as.data.frame(x)[-2L], is.numeric, NA)))
  last <- x[nrow(x), ]
  expect_equal(c(last$year, last$vegetation, last$total), c(2026, 5271678, 8243260))
  # A dash is missing, not zero
  expect_true(is.na(x$total[x$year == 2012]))
  expect_equal(cer_qcmr("latest", "1.1")$total, x$total)
  expect_error(cer_qcmr("latest", "7.7"), "has no sheet \"7.7\"")
  for (bad in list(1, 1.1, NA, c("1.1", "1.2"), NULL)) expect_error(cer_qcmr("latest", bad), "or one figure")
})

test_that("small numbers, remarks and pictures are not passed off as data", {
  local_site()
  expect_warning(x <- quiet(cer_qcmr("latest", "1.6")), "1 value .* missing")
  expect_true(is.na(x$accu_project_proponent[x$year == 2025 & x$quarter == "Q3"]))
  expect_equal(nrow(x), 7L)
  expect_match(attr(x, "notes")[1L], "^Number of accounts with >0 SMCs.*63")
  expect_error(cer_qcmr("latest", "1.3"), "only a picture", class = "cer_missing")
  a <- cer_qcmr("latest", "Figure A.2")
  expect_equal(a$anzsic[1L], "Oil and gas extraction")
  expect_equal(sum(a[[4L]]), 200)
})

test_that("months written once cover their weeks", {
  raw <- data.frame(a = c("Figure 9.1 Weeks", "Month", "Jan", NA, "Feb"), b = c(NA, "Week", "1", "2", "3"),
                    c = c(NA, "Supply", "10", "20", "30"))
  got <- cer:::qcmr_table(raw, "Figure 9.1")
  expect_equal(got$table, data.frame(month = c("Jan", "Jan", "Feb"), week = 1:3, supply = c(10, 20, 30)), ignore_attr = TRUE)
})

test_that("a site that does not answer is reported as such", {
  local_site(stats::setNames(list(503), cer_report(qcmr_page)))
  withr::local_options(cer.timeout = 5)
  expect_error(cer_qcmr(), "Could not look up", class = "cer_failed")
})
