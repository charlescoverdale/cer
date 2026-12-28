test_that("the register is read as published", {
  local_site()
  p <- quiet(cer_accu_projects())
  expect_s3_class(p, "cer_tbl")
  expect_equal(nrow(p), 13L)
  expect_true("M\u00e4puru Arnhem Land Fire Abatement (MALFA)" %in% p$project_name)
  expect_equal(p$project_name[p$project_id == "ERF157317"], "Rockhampton Landfill Gas Project")
  expect_type(p$accus_total_units_issued, "double")
  expect_s3_class(p$date_project_registered, "Date")
  # The two kinds of unit, and the years, make up the total
  expect_equal(p$accus_total_units_issued, p$kaccus_total_units_issued + p$nkaccus_total_units_issued)
  years <- as.data.frame(p)[grepl("units_issued_in_financial_year", names(p))]
  expect_equal(rowSums(years, na.rm = TRUE), p$accus_total_units_issued, ignore_attr = TRUE)
})

test_that("a project is revoked, completed or active", {
  local_site()
  p <- quiet(cer_accu_projects())
  expect_equal(p$status == "revoked", p$project_revoked == "Yes")
  expect_equal(p$status == "completed", p$project_revoked == "No" & p$crediting_period_end_date < Sys.Date())
  for (s in c("active", "completed", "revoked")) {
    expect_equal(cer_accu_projects(status = s)$project_id, p$project_id[p$status == s])
  }
})

test_that("projects are chosen by state and method", {
  local_site()
  p <- quiet(cer_accu_projects())
  nt <- cer_accu_projects(state = "NT")
  expect_equal(nt$project_id, p$project_id[grepl("Northern Territory", p$project_location)])
  expect_equal(cer_accu_projects(state = "northern territory")$project_id, nt$project_id)
  # A project in several states is found under each
  several <- p[grepl(",", p$project_location), ][1L, ]
  for (s in trimws(strsplit(several$project_location, ",")[[1L]])) {
    expect_true(several$project_id %in% cer_accu_projects(state = s)$project_id)
  }
  gas <- cer_accu_projects(method = c("landfill GAS", "savanna"))
  expect_equal(gas$project_id, p$project_id[grepl("Landfill Gas|Savanna", p$method)])
})

test_that("a choice that finds nothing gives the same columns, and a wrong one is an error", {
  local_site()
  p <- quiet(cer_accu_projects())
  # The method exists, but no project in the register uses it
  none <- cer_accu_projects(method = "oil and gas")
  expect_equal(nrow(none), 0L)
  expect_equal(vapply(none, function(x) class(x)[1L], ""), vapply(p, function(x) class(x)[1L], ""))
  expect_error(cer_accu_projects(method = "unicorns"), "No ACCU method has \"unicorns\"")
  expect_error(cer_accu_projects(method = ""), "`method` must be text")
  expect_error(cer_accu_projects(method = 3), "`method` must be text")
  expect_error(cer_accu_projects(state = "Bavaria"), "Not a state: \"Bavaria\"")
  expect_error(cer_accu_projects(state = character(0)), "`state` must be one or more")
  expect_error(cer_accu_projects(status = "open"), "`status` must be one of")
})

test_that("a renamed column is an error that names it", {
  text <- iconv(rawToChar(fixture("register.csv")), "CP1252", "UTF-8")
  local_site(at(REGISTER, sub("Project revoked", "Withdrawn", text, fixed = TRUE)))
  expect_error(quiet(cer_accu_projects()), "no column called \"project_revoked\"", class = "cer_layout_error")
})

test_that("the table of methods is whole", {
  m <- cer_accu_methods()
  expect_equal(nrow(m), 66L)
  expect_equal(sum(m$in_force), 12L)
  expect_false(anyDuplicated(m$instrument) > 0L)
  expect_true(all(m$source_url == sprintf("https://www.legislation.gov.au/%s/latest/text", m$instrument)))
  expect_equal(is.na(m$ended), m$in_force)
  expect_true(all(m$ended > m$commenced, na.rm = TRUE))
  expect_equal(cer_accu_methods(TRUE)$title, m$title[m$in_force])
  expect_equal(cer_accu_methods(FALSE)$title, m$title[!m$in_force])
  expect_error(cer_accu_methods("yes"), "TRUE, FALSE or NULL")
  # Read on the Federal Register of Legislation on 28 December 2026
  gas <- m[m$instrument == "F2015L00059", ]
  expect_equal(gas$title, "Carbon Credits (Carbon Farming Initiative\u2014Landfill Gas) Methodology Determination 2015")
})

test_that("a method is known by its title, by its link, or by neither", {
  known <- cer:::accu_methods_table()
  title <- known$title[1:3]
  link <- paste0("https://www.legislation.gov.au/", known$instrument[1:3], "/latest")
  expect_equal(cer:::accu_method_row(gsub("\u2014", " - ", title), "", known), 1:3)
  expect_equal(cer:::accu_method_row(rep("Another title", 3), link, known), 1:3)
  expect_true(is.na(cer:::accu_method_row("Another title", "x", known)))
  name <- cer:::accu_method_name(c(
    "Carbon Credits (Carbon Farming Initiative\u2014Landfill Gas) Methodology Determination 2015 (Compilation No. 1)",
    "Carbon Credits (Carbon Farming Initiative) (Reforestation and Afforestation\u20141.2) Methodology Determination 2013"
  ))
  expect_equal(name, c("Landfill Gas", "Reforestation and Afforestation"))
})
