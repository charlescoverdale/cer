# Builds inst/extdata/qcmr_headline_totals.csv from the newest Quarterly Carbon
# Market Report workbook, and its row in inst/extdata/sources.csv.
#
#   Rscript data-raw/qcmr_headline_totals.R          # shows, writes nothing
#   Rscript data-raw/qcmr_headline_totals.R write
#
# The figures are looked up by their titles, because their numbers change from
# one report to the next. The workbook holds the whole history as it stood at
# that report, so the table is rebuilt, not added to.

write <- "write" %in% commandArgs(trailingOnly = TRUE)
suppressMessages(devtools::load_all(quiet = TRUE))

figures <- cer_qcmr("latest")
report <- sub("^Figures in the ", "", attr(figures, "cer_title"))
message(report)

# One row per series: the start of the figure's title, the column, and so on.
series <- list(
  list("Australian carbon credit units (ACCUs) issued by method type", "total",
       "accu_issuances", "accu_cumulative_issuances", "accus"),
  list("Registered Australian Carbon Credit Unit (ACCU) Scheme projects by method type", "total",
       "accu_projects_registered", "accu_cumulative_projects_registered", "projects"),
  list("Australian carbon credit unit (ACCU) and Safeguard Mechanism credit unit (SMC) safeguard surrenders", "accus_surrendered",
       "safeguard_accu_surrenders", NA, "accus"),
  list("Australian carbon credit unit (ACCU) and Safeguard Mechanism credit unit (SMC) safeguard surrenders", "smcs_surrendered",
       "safeguard_smc_surrenders", NA, "smcs"),
  list("Large-scale generation certificates (LGCs) validated by technology type", "total",
       "lgc_validations", "lgc_cumulative_validations", "lgcs"),
  list("Small-scale rooftop solar installations and installed capacity", "installations",
       "sres_solar_installations", "sres_cumulative_solar_installations", "installations")
)

build <- function(s) {
  hit <- which(startsWith(tolower(figures$title), tolower(s[[1L]])))
  if (length(hit) != 1L) {
    print(as.data.frame(figures)[c("figure", "title")])
    stop("The title matches ", length(hit), " figures: ", s[[1L]])
  }
  figure <- suppressWarnings(cer_qcmr("latest", figures$figure[hit]))
  value <- figure[[s[[2L]]]]
  quarter <- paste0(figure$year, "-", figure$quarter)
  expected <- paste0(rep(2000:2099, each = 4), "-Q", 1:4)
  at <- match(quarter, expected)
  stopifnot(is.numeric(value), !anyNA(at), all(diff(at) == 1L))

  # The Regulator gives its own total for each year, in the last quarter shown.
  annual <- grep("^annual_total", names(figure), value = TRUE)[1L]
  if (s[[2L]] %in% c("total", "installations") && !is.na(annual)) {
    ours <- tapply(value, figure$year, sum, na.rm = TRUE)
    theirs <- tapply(figure[[annual]], figure$year, function(x) if (all(is.na(x))) NA else max(x, na.rm = TRUE))
    off <- which(ours != theirs)
    message(s[[3L]], ": ", length(theirs), " annual totals, ", sum(is.na(theirs)), " not given, ",
            length(off), " different", if (length(off)) paste0(" (", paste(names(off), ours[off], theirs[off], collapse = "; "), ")"))
  }

  # A dash means that there is no figure for that quarter.
  given <- !is.na(value)
  source <- sprintf("%s, %s, column '%s'", report, figures$figure[hit], s[[2L]])
  message("  dashes: ", sum(!given), " of ", length(value), if (any(!given)) paste0(" (", paste(range(quarter[!given]), collapse = " to "), ")"))
  row <- function(measure, value, note) data.frame(
    quarter = quarter[given], measure = measure, value = value, unit = s[[5L]], source = source, note = note)
  out <- row(s[[3L]], value[given], NA)
  if (!is.na(s[[4L]])) {
    out <- rbind(out, row(s[[4L]], cumsum(value[given]), sprintf("Sum of the quarters from %s", quarter[given][1L])))
  }
  if (s[[5L]] == "projects") {
    stopifnot(any(grepl("Revoked projects are excluded", attr(figure, "notes"))))
    out$note <- paste0(ifelse(is.na(out$note), "", paste0(out$note, ". ")), "Projects revoked since are left out")
  }
  out
}

table <- do.call(rbind, lapply(series, build))
table <- table[order(table$measure, table$quarter), ]
print(table[table$quarter == max(table$quarter), c("quarter", "measure", "value", "source")], row.names = FALSE)

old <- utils::read.csv("inst/extdata/qcmr_headline_totals.csv")
both <- merge(old, table, by = c("quarter", "measure"), suffixes = c("_old", "_new"), all = TRUE)
message(nrow(old), " rows before, ", nrow(table), " now; ",
        sum(both$value_old != both$value_new, na.rm = TRUE), " values changed; left out now: ",
        sum(is.na(both$value_new)), " (all zero before: ", all(both$value_old[is.na(both$value_new)] == 0), ")")

if (write) {
  write.csv(table, "inst/extdata/qcmr_headline_totals.csv", row.names = FALSE, na = "")
  bundled_stamp("qcmr_headline_totals.csv", attr(figures, "cer_source"),
                paste0("Headline totals from the ", report), attr(figures, "cer_sha256"))
  message("Written.")
}
