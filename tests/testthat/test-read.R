test_that("numbers are converted by rule and never turned into gaps", {
  expect_equal(cer:::cer_number(c("1,234", " 12.5 ", "-3", "1e+05", ".5", NA), "x"), c(1234, 12.5, -3, 1e5, 0.5, NA))
  expect_error(cer:::cer_number(c("1", "withheld"), "covered"), "covered.*withheld", class = "cer_layout_error")
  expect_error(cer:::cer_number("1.2.3", "x"), class = "cer_layout_error")
})

test_that("the ways the CER writes 'missing' are all missing", {
  expect_equal(cer:::cer_missing(c("-", "N/A", "'n/a", "", " nil ", "Not applicable", "0", "Nile")),
               c(rep(NA, 6), "0", "Nile"))
})

test_that("dates are day first, and Excel's day numbers are read", {
  expect_equal(cer:::cer_date(c("3/11/2026", "2026-11-03", "46329", "n.d.", NA)),
               as.Date(c("2026-11-03", "2026-11-03", "2026-11-03", NA, NA)))
  expect_equal(cer:::cer_month(c("Mar-23", "march 2023", "Sept 2024", "2023-03", "Foo-23")),
               as.Date(c("2023-03-01", "2023-03-01", "2024-09-01", NA, NA)))
})

test_that("postcodes keep their leading zero", {
  expect_equal(cer:::cer_postcode(c("800", "0800", "2000", 200, "3000.0", NA)),
               c("0800", "0800", "2000", "0200", "3000", NA))
})

test_that("a file that is not UTF-8 is read to the end", {
  path <- tempfile()
  writeBin(c(charToRaw("name,n\nCaf"), as.raw(0xE9), charToRaw(",1\nlast,2\n")), path)
  got <- cer:::cer_read(list(path = path, title = "a file"), "^name$")
  expect_equal(got$name, c("Caf\u00e9", "last"))
  expect_equal(got$n, c("1", "2"))
})

test_that("the header is found under titles and notes, and a missing one is an error", {
  path <- tempfile()
  writeLines(c("A title", "A note, with a comma", "Facility name,Total (t)", "x,1", ",", "y,2"), path)
  got <- cer:::cer_read(list(path = path, title = "a file"), "^Facility name$")
  expect_equal(got, data.frame(facility_name = c("x", "y"), total_t = c("1", "2")))
  expect_error(cer:::cer_read(list(path = path, title = "a file"), "^Station$"), "layout of a file has changed",
               class = "cer_layout_error")
})

test_that("years can be given in the ways people write them", {
  expect_identical(cer:::cer_year(2025, 2009), 2025L)
  expect_identical(cer:::cer_year("2024-25", 2009), 2025L)
  expect_identical(cer:::cer_year("2024/2025", 2009), 2025L)
  expect_identical(cer:::cer_year("1999-00", 1990), 2000L)
  for (bad in list("2024-26", 2008, 2024.5, NA, "latest", c(2024, 2025), "25")) {
    expect_error(cer:::cer_year(bad, 2009), "must be a financial year from 2009")
  }
})

test_that("states can be codes or names", {
  expect_equal(cer:::cer_state_code(c("nsw", "Queensland", "NSW")), c("NSW", "QLD"))
  expect_error(cer:::cer_state_code("Victorya"), "Not a state: \"Victorya\"")
  expect_error(cer:::cer_state_code(character(0)), "must be one or more")
})
