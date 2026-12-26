me <- list(list(name = "Smith, Jane"))

test_that("nothing is sent without being asked", {
  local_site()
  expect_error(cer_deposit_zenodo(), "nothing to deposit")
  quiet(cer_accu_contracts())
  quiet(cer_nger_electricity(2025))
  expect_message(d <- cer_deposit_zenodo(creators = me), "Nothing has been sent")
  expect_equal(d$files$name, c("carbon-abatement-contract-register-0.csv",
                               "greenhouse-and-energy-information-designated-generation-facility-2024-25.xlsx", "manifest.csv"))
  # The files themselves, not just a list of them
  expect_equal(cer_sha256(d$files$path[1L]), cer_sha256(fixture("contracts.csv")))
  expect_equal(d$payload$metadata$license, "cc-by-4.0")
  expect_match(d$payload$metadata$description, "Clean Energy Regulator, licensed under CC BY 4.0")
})

test_that("an upload needs a name and a token", {
  local_site()
  quiet(cer_accu_contracts())
  withr::local_envvar(ZENODO_TOKEN = NA, ZENODO_SANDBOX_TOKEN = NA)
  expect_error(cer_deposit_zenodo(upload = TRUE), "who is making the deposit")
  expect_error(cer_deposit_zenodo(creators = "Jane"), "who is making the deposit")
  expect_error(cer_deposit_zenodo(creators = me, upload = TRUE), "ZENODO_TOKEN")
  expect_error(cer_deposit_zenodo(creators = me, upload = TRUE, sandbox = TRUE), "ZENODO_SANDBOX_TOKEN")
  expect_error(cer_deposit_zenodo(upload = "yes"), "TRUE or FALSE")
})

test_that("a file changed since it was read is not deposited", {
  local_site()
  quiet(cer_accu_contracts())
  path <- list.files(getOption("cer.cache_dir"), full.names = TRUE)
  cat("x", file = path, append = TRUE)
  expect_error(cer_deposit_zenodo(creators = me), "changed since")
})

test_that("a draft is made with every file, and the token is not shown", {
  local_site()
  quiet(cer_accu_contracts())
  sent <- list()
  answer <- list(id = 42L, links = list(bucket = "https://sandbox.zenodo.org/api/files/abc", html = "https://sandbox.zenodo.org/deposit/42"),
                 metadata = list(prereserve_doi = list(doi = "10.5072/zenodo.42")))
  httr2::local_mocked_responses(function(req) {
    sent[[length(sent) + 1L]] <<- req
    httr2::response_json(201, body = answer)
  })
  expect_message(d <- cer_deposit_zenodo(creators = me, upload = TRUE, sandbox = TRUE, token = "secret"), "not public")
  expect_equal(d$doi, "10.5072/zenodo.42")
  expect_equal(vapply(sent, `[[`, "", "url"), c("https://sandbox.zenodo.org/api/deposit/depositions",
    "https://sandbox.zenodo.org/api/files/abc/carbon-abatement-contract-register-0.csv", "https://sandbox.zenodo.org/api/files/abc/manifest.csv"))
  expect_equal(vapply(sent[-1L], `[[`, "", "method"), c("PUT", "PUT"))
  expect_false(any(grepl("secret", capture.output(print(sent[[1L]])))))
})

test_that("a refusal is passed on", {
  local_site()
  quiet(cer_accu_contracts())
  httr2::local_mocked_responses(function(req) httr2::response_json(401, body = list(message = "Bad token")))
  expect_error(cer_deposit_zenodo(creators = me, upload = TRUE, token = "x"), "HTTP 401.*Bad token.*Check the token")
  n <- 0L
  httr2::local_mocked_responses(function(req) {
    n <<- n + 1L
    if (n > 1L) return(httr2::response_json(500, body = list(message = "Full")))
    httr2::response_json(201, body = list(id = 1L, links = list(bucket = "https://zenodo.org/api/files/a", html = "https://zenodo.org/deposit/1")))
  })
  expect_error(cer_deposit_zenodo(creators = me, upload = TRUE, token = "x"), "not all files were uploaded \\(0 of 2\\)")
})
