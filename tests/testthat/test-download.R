reg <- cer_doc("accu-scheme-project-register-0")

test_that("a file is downloaded once and then read from the cache", {
  asked <- local_site()
  expect_message(cer_accu_projects(), "Downloading")
  expect_no_message(cer_accu_projects())
  expect_length(asked(), 1L)
})

test_that("an old copy is fetched again, and used with a warning if that fails", {
  asked <- local_site()
  first <- quiet(cer_accu_projects())
  path <- file.path(getOption("cer.cache_dir"), cer:::cer_cache_name(reg))
  Sys.setFileTime(path, Sys.time() - 3 * 86400)
  expect_message(cer_accu_projects(), "Downloading")
  expect_length(asked(), 2L)

  Sys.setFileTime(path, Sys.time() - 3 * 86400)
  day <- format(file.mtime(path), "%Y-%m-%d")
  httr2::local_mocked_responses(function(req) httr2::response(403))
  expect_warning(again <- quiet(cer_accu_projects()), paste("Using the copy from", day))
  expect_equal(nrow(again), nrow(first))
  expect_equal(format(attr(again, "cer_retrieved"), "%Y-%m-%d"), day)
})

test_that("'no such file' and 'no answer' are told apart", {
  local_site(stats::setNames(list(NULL), reg))
  expect_error(quiet(cer_accu_projects()), "There is nothing at", class = "cer_missing")
  local_site(stats::setNames(list(403), reg))
  expect_error(quiet(cer_accu_projects()), "HTTP 403", class = "cer_failed")
})

test_that("a web page, a PDF, an empty reply or half a workbook is not saved as data", {
  wb <- cer_doc("sres-postcode-data-installations-2011-to-present-and-totals")
  half <- readBin(fixture("sres_installations.xlsx"), "raw", 4000)
  try_with <- function(body) {
    local_site(stats::setNames(list(body), wb))
    e <- tryCatch(quiet(cer_sres_installations()), error = function(e) e)
    expect_s3_class(e, "cer_download_error")
    expect_length(list.files(getOption("cer.cache_dir")), 0L)
    conditionMessage(e)
  }
  expect_match(try_with("<!DOCTYPE html><html>Sorry</html>"), "web page")
  expect_match(try_with("%PDF-1.7 ..."), "PDF")
  expect_match(try_with(raw(0)), "empty reply")
  expect_match(try_with(half), "cut short")
})

test_that("a changed file is said to have changed", {
  local_site()
  quiet(cer_accu_contracts())
  path <- file.path(getOption("cer.cache_dir"), cer:::cer_cache_name(cer_doc("carbon-abatement-contract-register-0")))
  cat("\n", file = path, append = TRUE)
  Sys.setFileTime(path, Sys.time() - 3 * 86400)
  expect_message(cer_accu_contracts(), "has changed this file")
})

test_that("a long wait asked for by the server is reported, not slept through", {
  waits <- function(after) {
    resp <- httr2::response(503, headers = list(`Retry-After` = after))
    req <- NULL
    local_mocked_bindings(req_perform = function(r, ...) { req <<- r; stop("not sent") }, .package = "httr2")
    cer:::cer_perform("https://cer.gov.au/x")
    req$policies$retry_is_transient(resp)
  }
  expect_true(waits("5"))
  expect_false(waits("3600"))
})

test_that("options are checked", {
  local_site()
  withr::local_options(cer.cache_ttl = "day")
  expect_error(cer_accu_projects(), "cer.cache_ttl")
})
