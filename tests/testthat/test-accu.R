test_that("the register is read as published", {
  local_site()
  p <- quiet(cer_accu_projects())
  expect_s3_class(p, "cer_tbl")
  expect_equal(nrow(p), 13L)
  expect_true("M\u00e4puru Arnhem Land Fire Abatement (MALFA)" %in% p$project_name)
  one <- p[p$project_id == "ERF157317", ]
  expect_equal(one$project_name, "Rockhampton Landfill Gas Project")
  expect_type(p$accus_total_units_issued, "double")
  expect_s3_class(p$date_project_registered, "Date")
  # The two kinds of unit make up the total
  expect_equal(p$accus_total_units_issued, p$kaccus_total_units_issued + p$nkaccus_total_units_issued)
})

test_that("status comes from the register and the end of the crediting period", {
  local_site()
  p <- quiet(cer_accu_projects())
  expect_equal(p$status == "revoked", p$project_revoked == "Yes")
  done <- p$status == "completed"
  expect_true(all(p$crediting_period_end_date[done] < Sys.Date()))
  expect_equal(sum(vapply(c("active", "completed", "revoked"), function(s) nrow(cer_accu_projects(status = s)), 1L)),
               nrow(p))
})

test_that("filters filter", {
  local_site()
  p <- quiet(cer_accu_projects())
  nt <- cer_accu_projects(state = "NT")
  expect_true(all(grepl("Northern Territory", nt$project_location)))
  expect_equal(nrow(nt), sum(grepl("Northern Territory", p$project_location)))
  expect_equal(cer_accu_projects(state = "Northern Territory")$project_id, nt$project_id)
  # A project in several states is found under each
  several <- p[grepl(",", p$project_location), ][1L, ]
  for (s in trimws(strsplit(several$project_location, ",")[[1L]])) {
    expect_true(several$project_id %in% cer_accu_projects(state = s)$project_id)
  }
  gas <- cer_accu_projects(method = "landfill GAS")
  expect_true(all(grepl("Landfill Gas", gas$method)))
  expect_gt(nrow(gas), 0L)
  expect_equal(nrow(cer_accu_projects(method = "(landfill")), 0L)
  expect_error(cer_accu_projects(method = ""), "text to look for")
  expect_error(cer_accu_projects(state = "Bavaria"), "Not a state")
})

test_that("issuances have a net column and can be chosen by project and date", {
  local_site()
  a <- quiet(cer_accu_issuances())
  expect_equal(a$accus_net, a$accus_total_units_issued - a$accus_relinquished)
  expect_equal(cer_accu_issuances(project_id = "erf157317")$project_id, "ERF157317")
  expect_warning(none <- cer_accu_issuances(project_id = "ERF1"), "Not in the project register: \"ERF1\"")
  expect_equal(nrow(none), 0L)
  early <- cer_accu_issuances(to = "2015-06-30")
  expect_true(all(early$crediting_period_start_date <= as.Date("2015-06-30")))
  expect_lt(nrow(early), nrow(a))
  expect_error(cer_accu_issuances(from = "2020-01-01", to = "2019-01-01"), "is after")
  expect_error(cer_accu_issuances(from = "soon"), "single date")
  back <- cer_accu_relinquishments()
  expect_gt(nrow(back), 0L)
  expect_true(all(back$accus_relinquished > 0))
})

test_that("contracts are chosen by the month of the auction", {
  local_site()
  k <- quiet(cer_accu_contracts())
  expect_equal(nrow(k), 7L)
  expect_s3_class(k$auction_date, "Date")
  expect_equal(k$original_volume_of_abatement_committed_under_contract[1:2], c(179818, 149000))
  march <- cer_accu_contracts("2023-03")
  expect_equal(unique(march$auction_date), as.Date("2023-03-01"))
  expect_equal(cer_accu_contracts("Mar-23")[[1L]], march[[1L]])
  expect_equal(cer_accu_contracts("March 2023")[[1L]], march[[1L]])
  expect_warning(cer_accu_contracts("2019-01"), "No auction was held in")
  expect_error(cer_accu_contracts("auction 3"), "month of an auction")
})

test_that("a renamed column is an error that says so", {
  text <- readBin(fixture("register.csv"), "raw", 1e6)
  changed <- charToRaw(sub("Project revoked", "Withdrawn", iconv(rawToChar(text), "CP1252", "UTF-8"), fixed = TRUE))
  local_site(stats::setNames(list(changed), cer_doc("accu-scheme-project-register-0")))
  expect_error(quiet(cer_accu_projects()), "no longer has a project_revoked column", class = "cer_layout_error")
})
