test_that("the table of methods is whole", {
  m <- cer_accu_methods()
  expect_equal(nrow(m), 66L)
  expect_equal(sum(m$in_force), 12L)
  expect_false(anyDuplicated(m$instrument) > 0L)
  expect_true(all(grepl("^F20[0-9]{2}L[0-9]{5}$", m$instrument)))
  expect_equal(is.na(m$ended), m$in_force)
  expect_true(all(m$ended > m$commenced, na.rm = TRUE))
  expect_equal(nrow(cer_accu_methods(TRUE)) + nrow(cer_accu_methods(FALSE)), 66L)
  expect_error(cer_accu_methods("yes"), "TRUE, FALSE or NULL")
})

test_that("a method's law is found by name", {
  # Titles read on the Federal Register of Legislation on 2026-12-26
  m <- cer_accu_methods()
  title <- function(...) {
    m$title[match(cer_method_determination(...), m$source_url)]
  }
  expect_match(title("HIR"), "Human-Induced Regeneration of a Permanent Even-Aged Native Forest.*1\\.1")
  expect_equal(title("CCS"), "Carbon Credits (Carbon Farming Initiative\u2014Carbon Capture and Storage) Methodology Determination 2021")
  expect_match(title("Plantation Forestry"), "2022$")
  expect_match(title("Plantation Forestry", year = 2017), "2017$")
  expect_match(cer_method_determination("Reforestation by Environmental or Mallee Plantings-FullCAM"), "F2024L01473")
  # Remade within the year: the newest version is given
  expect_match(title("Reforestation and Afforestation", year = 2013), "1\\.2")
  expect_error(cer_method_determination("Plantation Forestry", year = 2015), "not 2015")
  expect_error(cer_method_determination("Cold fusion"), "No ACCU method is called")
  expect_error(cer_method_determination("savanna"), "matches several")
})

test_that("legal titles become short names", {
  expect_equal(
    cer:::accu_method_name(c(
      "Carbon Credits (Carbon Farming Initiative\u2014Landfill Gas) Methodology Determination 2015",
      "Carbon Credits (Carbon Farming Initiative-Landfill Gas) Methodology Determination 2015 (Compilation No. 1)",
      "Carbon Credits (Carbon Farming Initiative) (Reforestation and Afforestation-1.1) Methodology Determination 2013"
    )),
    c("Landfill Gas", "Landfill Gas", "Reforestation and Afforestation")
  )
  expect_equal(cer:::accu_method_version("X (Y) (Reforestation and Afforestation\u20141.2) Methodology Determination 2013"), "1.2")
})

test_that("every project gets its method, also where the CER words the title differently", {
  local_site()
  p <- quiet(cer_accu_projects())
  expect_true(all(p$method_name %in% cer_accu_methods()$method))
  odd <- p[grepl("Native Tree Species", p$method), ]
  expect_match(odd$method_name, "^Quantifying Carbon Sequestration by Permanent Environmental Plantings of Native Species")
})

test_that("only the methods the Review examined carry its recommendation", {
  local_site()
  p <- quiet(cer_accu_projects())
  expect_true(all(p$chubb_recommendation[grepl("Human-Induced", p$method)] == 8))
  expect_true(all(p$chubb_recommendation[grepl("Avoided Deforestation", p$method)] == 9))
  expect_true(all(p$chubb_recommendation[grepl("Landfill Gas", p$method)] == 10))
  expect_true(all(is.na(p$chubb_recommendation[!grepl("Human-Induced|Avoided Deforestation|Landfill Gas", p$method)])))
  # A later method with the same name was not examined
  expect_equal(cer:::accu_review(rep("Reducing Methane Emissions from Landfill Gas", 2),
                                 as.Date(c("2021-01-01", "2025-11-28")))$recommendation, c(10L, NA))
})

test_that("the Review's findings are given without the old tiers", {
  r <- cer_method_integrity()
  expect_equal(names(r), c("method", "recommendation", "finding", "page"))
  expect_equal(r$recommendation, c(8L, 9L, 10L, NA))
  expect_error(cer_method_integrity(tier = "high"), "this package's own opinion")
  expect_error(cer_method_integrity(status = "active"), "have been removed")
})

test_that("ACCUs are split without losing any", {
  local_site()
  p <- quiet(cer_accu_projects())
  a <- cer_accu_aggregate(p)
  expect_equal(sum(a$projects), nrow(p))
  expect_equal(sum(a$accus_total_units_issued_sum), sum(p$accus_total_units_issued))
  expect_equal(sum(a$share_pct), 100)
  expect_equal(cer_accu_aggregate(cer_accu_issuances(), "accus_net")$projects, a$projects[match(
    cer_accu_aggregate(cer_accu_issuances(), "accus_net")$method_group, a$method_group)])
  expect_equal(nrow(cer_accu_aggregate(p[0, ])), 0L)
  expect_error(cer_accu_aggregate(p, "project_name"), "column of numbers")
  expect_error(cer_accu_aggregate(data.frame(x = 1)), "cer_accu_projects")
  expect_warning(cer_accu_aggregate(p, warn_contested_pct = 0.1), "no longer used")
})
