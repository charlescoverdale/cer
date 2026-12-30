# The heading of a table, and of tables stacked with rbind().

test_that("a stack of years is not headed by its first year", {
  one <- function(year, day) {
    new_cer_tbl(data.frame(year = year), list(url = paste0("https://cer.gov.au/", year), retrieved = as.Date(day)),
                paste("Safeguard facilities,", year))
  }
  x <- one("2016-17", "2026-12-01")
  both <- rbind(x, one("2017-18", "2026-12-03"))
  expect_identical(capture.output(print(both))[1:5], c(
    "# Title:     Safeguard facilities, 2016-17 + Safeguard facilities, 2017-18",
    "# Source:    https://cer.gov.au/2016-17 and 1 more", "# Licence:   CC BY 4.0",
    "# Retrieved: 2026-12-01 to 2026-12-03", "# Size:      2 rows, 1 columns"
  ))
  years <- do.call(rbind, lapply(2017:2025, function(y) one(paste0(y - 1, "-", y - 2000), "2026-12-01")))
  expect_output(print(tail(years, 1)), "Safeguard facilities, 2016-17 and 8 other tables")
  expect_output(print(tail(years, 1)), "Retrieved: 2026-12-01\n", fixed = TRUE)
  expect_identical(rbind(x, data.frame(year = "z")), data.frame(year = c("2016-17", "z")))
  expect_output(print(rbind(NULL, x)), "Safeguard facilities, 2016-17\n", fixed = TRUE)
  expect_output(print(rbind(x, x)), "Source:    https://cer.gov.au/2016-17\n", fixed = TRUE)
})
