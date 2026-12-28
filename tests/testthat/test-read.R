test_that("numbers and dates are converted by rule and never turned into gaps", {
  expect_equal(cer:::cer_number(c("1,234", " 12.5 ", "-3", "1e+05", ".5", NA), "x"), c(1234, 12.5, -3, 1e5, 0.5, NA))
  for (bad in c("withheld", "1.2.3", "<100")) {
    expect_error(cer:::cer_number(c("1", bad), "covered"), "covered.*is not a number", class = "cer_layout_error")
  }
  expect_equal(cer:::cer_date(c("3/11/2026", "2026-11-03", "46329", NA), "x"), as.Date(c(rep("2026-11-03", 3), NA)))
  for (bad in c("n.d.", "31/02/2026", "11-2026")) {
    expect_error(cer:::cer_date(bad, "ended"), "ended.*is not a date", class = "cer_layout_error")
  }
})

test_that("the ways the CER writes 'missing' are all missing", {
  expect_equal(cer:::cer_missing(c("-", "N/A", "'n/a", "", " nil ", "Not applicable", "0", "Nile")),
               c(rep(NA, 6), "0", "Nile"))
})

test_that("postcodes keep their leading zero", {
  expect_equal(cer:::cer_postcode(c("800", "0800", "2000", 200, "3000.0", NA)),
               c("0800", "0800", "2000", "0200", "3000", NA))
})

test_that("a file that is not UTF-8 is read to the end", {
  path <- withr::local_tempfile()
  writeBin(c(charToRaw("name,n\nCaf"), as.raw(0xE9), charToRaw(",1\nlast,2\n")), path)
  got <- cer:::cer_read(list(path = path, title = "a file"), "^name$")
  expect_equal(got, data.frame(name = c("Caf\u00e9", "last"), n = c("1", "2")))
})

test_that("the header is found under titles and notes", {
  path <- withr::local_tempfile()
  read <- function(lines, header = "^Facility name$") {
    writeLines(lines, path)
    cer:::cer_read(list(path = path, title = "a file"), header)
  }
  expect_equal(read(c("A title", "A note, with a comma", "Facility name,Total (t)", "x,1", ",", "y,2")),
               data.frame(facility_name = c("x", "y"), total_t = c("1", "2")))
  expect_error(read("a,b"), "column names could not be found", class = "cer_layout_error")
  expect_error(read("Facility name,Total"), "no rows", class = "cer_layout_error")
  writeBin(charToRaw("PK not a workbook"), path)
  expect_error(cer:::cer_read(list(path = path, title = "a file"), "x"), "saved copy of a file.*cer_clear_cache",
               class = "cer_layout_error")
})

test_that("columns get one set of names, and a new one is noticed", {
  spec <- c(name = "^(name|title)$", tonnes = "^t(onnes)?$")
  expect_equal(cer:::cer_standard(data.frame(title = "a", t = "1"), spec, "x", "name"), data.frame(name = "a", tonnes = "1"))
  expect_true(is.na(cer:::cer_standard(data.frame(title = "a"), spec, "x", "name")$tonnes))
  expect_error(cer:::cer_standard(data.frame(t = "1"), spec, "x", "name"), "no column called \"name\"")
  expect_error(cer:::cer_standard(data.frame(name = "a", title = "b"), spec, "x", "name"), "More than one column")
  expect_warning(out <- cer:::cer_standard(data.frame(name = "a", extra = "z"), spec, "x", "name"), "1 new column.*extra")
  expect_equal(out$extra, "z")
})

test_that("years can be given in the ways people write them", {
  for (good in list(2025, 2025L, "2025", "2024-25", " 2024/2025 ", "2024\u201325")) {
    expect_identical(cer:::cer_year(good, 2009), 2025L)
  }
  expect_identical(cer:::cer_year("1999-00", 1990), 2000L)
  for (bad in list("2024-26", 2008, 2024.5, NA, "latest", c(2024, 2025), "25", TRUE, NULL, Inf, data.frame(a = 1:2))) {
    expect_error(cer:::cer_year(bad, 2009), "`year` must be one financial year from 2008-09")
  }
})
