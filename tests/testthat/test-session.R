test_that("the manifest lists each file once, with its digest", {
  local_site()
  expect_equal(nrow(cer_manifest()), 0L)
  p <- quiet(cer_accu_projects())
  cer_accu_projects(state = "NT")
  quiet(cer_accu_contracts())
  m <- cer_manifest()
  expect_equal(nrow(m), 2L)
  expect_equal(m$url[1L], cer_doc("accu-scheme-project-register-0"))
  expect_equal(m$sha256[1L], attr(p, "cer_sha256"))
  expect_equal(m$sha256[1L], cer_sha256(fixture("register.csv")))
  expect_equal(m$size_bytes[1L], file.size(fixture("register.csv")))
  cer_manifest_clear()
  expect_equal(nrow(cer_manifest()), 0L)
})

test_that("the manifest can be written and read back", {
  local_site()
  quiet(cer_accu_contracts())
  csv <- withr::local_tempfile(fileext = ".csv")
  cer_manifest_write(csv)
  expect_equal(utils::read.csv(csv)$sha256, cer_manifest()$sha256)
  yaml <- withr::local_tempfile(fileext = ".yml")
  cer_manifest_write(yaml)
  expect_match(readLines(yaml)[1L], "^- url: \"https://cer.gov.au")
  expect_error(cer_manifest_write("manifest.txt"), "Cannot tell the format")
  skip_if_not_installed("jsonlite")
  expect_equal(jsonlite::fromJSON(cer_manifest("json"))$sha256, cer_manifest()$sha256)
  expect_equal(cer:::cer_to_yaml(data.frame(a = "say \"hi\" \\ there", b = NA)), "- a: \"say \\\"hi\\\" \\\\ there\"\n  b: null")
})

test_that("the digest is the published one", {
  # The one-block example in FIPS 180-4's test vectors
  path <- withr::local_tempfile()
  writeBin(charToRaw("abc"), path)
  expect_equal(cer_sha256(path), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
  expect_identical(cer_sha256(tempfile()), NA_character_)
  expect_error(cer_sha256(NA), "path of one file")
})

test_that("a snapshot date is a label on what follows", {
  local_site()
  cer_snapshot("2026-04-24")
  p <- quiet(cer_accu_projects())
  expect_equal(cer_snapshot(), as.Date("2026-04-24"))
  expect_output(print(p), "Snapshot: +2026-04-24")
  expect_equal(cer_manifest()$snapshot_date, "2026-04-24")
  expect_match(cer_cite(p), "Snapshot 2026-04-24")
  cer_snapshot(NULL)
  expect_null(cer_snapshot())
  expect_error(cer_snapshot("someday"), "single date")
})

test_that("a citation says what the file was and when it was read", {
  local_site()
  p <- quiet(cer_accu_projects())
  day <- format(Sys.time(), "%Y-%m-%d")
  text <- cer_cite(p)
  expect_match(text, paste0("^Clean Energy Regulator\\. ACCU Scheme project register\\. Retrieved ", day, " from https://"))
  expect_match(text, substr(cer_sha256(fixture("register.csv")), 1, 16))
  expect_match(cer_cite(p, "bibtex"), "^@misc\\{cer_accu_scheme_project_register_[0-9]{8},")
  expect_match(cer_cite(p, "apa", doi = "10.5281/zenodo.1"), "https://doi.org/10.5281/zenodo.1$")
  # The law is not the Regulator's
  expect_match(cer_cite(cer_accu_methods()), "^Australian Government\\. ACCU Scheme methods")
  expect_match(cer_cite("https://cer.gov.au/x/some-page"), "some-page")
  expect_error(cer_cite(mtcars), "must be a table from this package")
  expect_error(cer_cite(p, doi = "zenodo"), "must look like")
})

test_that("tables print with their source, and a selection of rows keeps it", {
  local_site()
  p <- quiet(cer_accu_projects())
  out <- capture.output(print(p[1:2, ]))
  expect_match(out[1L], "^# Title: +ACCU Scheme project register")
  expect_true(any(grepl("^# Size: +2 rows, [0-9]+ columns", out)))
  expect_false(any(grepl("^# ", capture.output(print(p[, 1:2])))))
})

test_that("clearing the cache deletes this package's files only", {
  asked <- local_site()
  quiet(cer_accu_projects())
  dir <- getOption("cer.cache_dir")
  own <- c("thesis.docx", "accu_2024.csv", "2024_0100.csv", "cer_notes.txt")
  for (f in own) writeLines("x", file.path(dir, f))
  writeLines("x", file.path(dir, "0000012345_0100.csv"))
  dir.create(file.path(dir, "results"))
  expect_equal(cer_cache_info()$n_files, 2L)
  expect_message(expect_message(cer_clear_cache(), "Deleted 2 downloaded files"), "Left 5 other")
  expect_setequal(list.files(dir), c(own, "results"))
  quiet(cer_accu_projects())
  expect_length(asked(), 2L)
})

test_that("in the package's own folder everything is cleared", {
  withr::local_envvar(R_USER_CACHE_DIR = withr::local_tempdir())
  withr::local_options(cer.cache_dir = NULL)
  dir <- tools::R_user_dir("cer", "cache")
  dir.create(dir, recursive = TRUE)
  writeLines("x", file.path(dir, "from_an_old_version.rds"))
  quiet(cer_clear_cache())
  expect_length(list.files(dir), 0L)
})

test_that("addresses of laws are built from a proper number only", {
  expect_equal(cer_legislative_instrument(" f2024l01473 "), "https://www.legislation.gov.au/F2024L01473/latest/text")
  expect_equal(cer_legislative_instrument("C2011A00101"), "https://www.legislation.gov.au/C2011A00101/latest/text")
  for (bad in list("F2024L1", "2024", NA, c("F2024L01473", "F2015L00398"), 5)) {
    expect_error(cer_legislative_instrument(bad), "must be a number from the Federal Register")
  }
})

test_that("projects take the column names of OffsetsDB", {
  local_site()
  p <- quiet(cer_accu_projects())
  x <- cer_to_carbondata(p)
  # The columns of the projects file of 2026-06-01, less those the CER has not
  offsets <- c("country", "issued", "listed_at", "name", "project_id", "project_type", "proponent", "registry", "retired", "status")
  expect_setequal(setdiff(names(x), "method_name"), offsets)
  expect_equal(sum(x$issued), sum(p$accus_total_units_issued))
  expect_equal(as.Date(x$listed_at), p$date_project_registered)
  expect_true(all(is.na(x$retired)))
  expect_equal(nrow(cer_to_carbondata(p[0, ])), 0L)
  expect_error(cer_to_carbondata(mtcars), "cer_accu_projects")
})
