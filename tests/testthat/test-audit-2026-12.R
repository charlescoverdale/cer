# Regression tests for the faults found by the December 2026 audit.

test_that("clearing the cache leaves the user's own files alone", {
  dir <- tempfile("project_")
  dir.create(file.path(dir, "results"), recursive = TRUE)
  op <- options(cer.cache_dir = dir)
  on.exit({
    options(op)
    unlink(dir, recursive = TRUE)
  }, add = TRUE)
  cached <- c("0000012345_0100.csv", "0000012345_0100.csv.sha256")
  own <- c(
    "thesis.docx",
    "my_data.rds",
    "accu_2024.csv",
    "2024_0100.csv",
    "results/model.csv"
  )
  for (f in cached) writeLines("x", file.path(dir, f))
  for (f in own) writeLines("a,b", file.path(dir, f))
  expect_equal(suppressMessages(cer_cache_info())$n_files, length(cached))
  suppressMessages(cer_clear_cache())
  expect_setequal(list.files(dir, recursive = TRUE), own)
})

test_that("the package's own cache folder is emptied whatever the file names", {
  home <- tempfile("cache_home_")
  old_env <- Sys.getenv("R_USER_CACHE_DIR", unset = NA)
  Sys.setenv(R_USER_CACHE_DIR = home)
  op <- options(cer.cache_dir = NULL)
  on.exit({
    options(op)
    if (is.na(old_env)) Sys.unsetenv("R_USER_CACHE_DIR") else Sys.setenv(R_USER_CACHE_DIR = old_env)
    unlink(home, recursive = TRUE)
  }, add = TRUE)
  dir <- tools::R_user_dir("cer", "cache")
  dir.create(dir, recursive = TRUE)
  writeLines("x", file.path(dir, "file_from_an_old_version.rds"))
  suppressMessages(cer_clear_cache())
  expect_length(list.files(dir, recursive = TRUE), 0L)
})
