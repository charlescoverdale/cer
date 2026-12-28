test_that("a file is downloaded once and then read from the folder", {
  asked <- local_site()
  expect_message(p <- cer_accu_projects(), "Downloading the ACCU project register")
  expect_no_message(cer_accu_projects())
  quiet(cer_nger_corporate(2025))
  expect_length(asked(), 4L)
  expect_no_message(cer_nger_corporate(2025))
  expect_length(asked(), 4L)
  # The print says where the data came from
  out <- capture.output(print(p[1:2, ]))
  expect_match(out[2L], REGISTER, fixed = TRUE)
  expect_match(out[4L], format(Sys.Date()))
  expect_match(out[5L], "2 rows, 78 columns")
})

test_that("without the website, old copies are used with one warning that gives their date", {
  local_site()
  p <- quiet(cer_accu_projects())
  s <- quiet(cer_safeguard_facilities())
  e <- quiet(cer_nger_electricity(2025))
  make_old(3)
  day <- format(Sys.Date() - 3)
  unplug()
  for (case in list(list(p, function() cer_accu_projects()), list(s, function() cer_safeguard_facilities()),
                    list(e, function() cer_nger_electricity(2025)))) {
    said <- testthat::capture_warnings(again <- quiet(case[[2L]]()))
    expect_length(said, 1L)
    expect_match(said, paste("saved on", day))
    expect_match(said, "Could not resolve host")
    expect_equal(as.data.frame(again), as.data.frame(case[[1L]]), ignore_attr = TRUE)
  }
})

test_that("without the website or a copy, the error says what, where and why", {
  local_site()
  unplug()
  expect_error(quiet(cer_accu_projects()), "Could not download the ACCU project register.*Could not resolve host.*accu-scheme",
               class = "cer_download_error")
  expect_error(cer_nger_corporate(), "Could not download NGER corporate data.*annual-nger-data-publication",
               class = "cer_download_error")
  serve(at(REGISTER, 403))
  expect_error(quiet(cer_accu_projects()), "HTTP 403", class = "cer_download_error")
  serve(at(REGISTER, NULL))
  expect_error(quiet(cer_accu_projects()), "nothing at this address any more", class = "cer_download_error")
  expect_length(saved(), 0L)
})

test_that("a web page, a PDF, an empty reply, half a workbook or another table is not saved as data", {
  local_site()
  wb <- cer_doc("sres-postcode-data-installations-2011-to-present-and-totals")
  said <- function(url, body, f) {
    serve(at(url, body))
    e <- tryCatch(quiet(f()), cer_download_error = function(e) e)
    expect_s3_class(e, "cer_download_error")
    expect_length(saved(), 0L)
    conditionMessage(e)
  }
  expect_match(said(wb, page("/"), cer_sres_installations), "a web page instead of the file")
  expect_match(said(wb, "%PDF-1.7 ...", cer_sres_installations), "a PDF instead")
  expect_match(said(wb, raw(0), cer_sres_installations), "empty reply")
  expect_match(said(wb, fixture("sres_installations.xlsx")[1:4000], cer_sres_installations), "cut short")
  expect_match(said(wb, "a,b\n1,2\n", cer_sres_installations), "a text file instead of a workbook")
  expect_match(said(REGISTER, "a,b\n1,2\n", cer_accu_projects), "no longer has the columns")
  expect_match(said(SAFEGUARD, page("/news"), cer_safeguard_facilities), "no longer links the data")
  expect_match(said(SAFEGUARD, "{}", cer_safeguard_facilities), "other than a web page")
})

test_that("a good copy survives a changed website", {
  local_site()
  s <- quiet(cer_safeguard_facilities())
  make_old()
  serve(at(SAFEGUARD, page("/news")))
  expect_warning(again <- quiet(cer_safeguard_facilities()), "no longer links the data")
  expect_equal(as.data.frame(again), as.data.frame(s), ignore_attr = TRUE)
})

test_that("a busy server is tried again, but not if it asks for a long wait", {
  req <- NULL
  local_mocked_bindings(req_perform = function(r, ...) { req <<- r; stop("not sent") }, .package = "httr2")
  cer:::cer_request("https://cer.gov.au/x")
  again <- function(code, ...) req$policies$retry_is_transient(httr2::response(code, headers = list(...)))
  expect_true(again(503))
  expect_true(again(429, `Retry-After` = "5"))
  expect_false(again(503, `Retry-After` = "3600"))
  expect_false(again(404))
})

test_that("options are checked", {
  local_site()
  withr::with_options(list(cer.cache_ttl = "day"), expect_error(cer_accu_projects(), "cer.cache_ttl"))
  withr::with_options(list(cer.cache_dir = 1), expect_error(cer_accu_projects(), "cer.cache_dir"))
})

test_that("clearing the folder leaves the user's own files alone", {
  local_site()
  quiet(cer_accu_projects())
  own <- file.path(getOption("cer.cache_dir"), "my-notes.csv")
  file.create(own)
  expect_message(cer_clear_cache(), "Deleted 1 downloaded file ")
  expect_equal(basename(saved()), "my-notes.csv")
  expect_message(cer_clear_cache(), "Deleted 0 downloaded files")
})
