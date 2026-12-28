# Builds the small files in tests/testthat/fixtures/ from the Clean Energy Regulator's own,
# so that the tests read what the Regulator really sends: the same titles, notes, headings,
# encodings and odd cells, with a few rows each.
#
#   Rscript data-raw/test_fixtures.R
#
# The Regulator's files are licensed under CC BY 4.0. writexl is only needed here.

pkgload::load_all(quiet = TRUE)
out <- "tests/testthat/fixtures"
download <- function(slug) cer_get(paste0("https://cer.gov.au/document/", slug), slug, function(path) NULL)$path

# --- The register, in its own encoding -----------------------------------------

path <- download("accu-scheme-project-register-0")
raw <- cer_rows(path)
d <- cer_table(raw, "^Project ID$", "the register")
first <- function(test) d$project_id[which(test)[1L]]
revoked <- d$project_revoked == "Yes"
back <- suppressWarnings(as.numeric(gsub(",", "", d$total_number_of_kaccus_units_relinquished)))
want <- c("ERF212525",  # a letter outside ASCII in the name
          "ERF101930", "ERF157317", "EOP100182",
          first(grepl("Human-Induced", d$method) & !revoked), first(grepl("Avoided Deforestation", d$method)),
          first(grepl("Carbon Capture", d$method)), first(grepl("Native Tree Species", d$method)),
          first(grepl("Nation Wide", d$project_location)), first(grepl(",", d$project_location)),
          first(revoked), first(!is.na(back) & back > 0), first(grepl("Savanna.*2026", d$method)))
con <- textConnection("text", "w", local = TRUE)
utils::write.table(raw[c(1L, 1L + which(d$project_id %in% want)), ], con, sep = ",", row.names = FALSE,
                   col.names = FALSE, qmethod = "double")
close(con)
text <- enc2utf8(paste0(text, "\r\n", collapse = ""))
bytes <- readBin(path, "raw", file.size(path))
utf8 <- validUTF8(rawToChar(bytes[bytes != as.raw(0)]))
writeBin(if (utf8) charToRaw(text) else iconv(text, "UTF-8", "CP1252", toRaw = TRUE)[[1L]], file.path(out, "register.csv"))

# --- Workbooks -------------------------------------------------------------------

# Rows and columns of the sheets of a workbook, chosen by `pick`.
book <- function(slug, name, sheets = NULL, pick) {
  path <- download(slug)
  if (is.null(sheets)) sheets <- readxl::excel_sheets(path)
  parts <- lapply(stats::setNames(sheets, sheets), function(s) {
    x <- pick(cer_rows(path, s))
    names(x) <- paste0("c", seq_along(x))
    x
  })
  writexl::write_xlsx(parts, file.path(out, name), col_names = FALSE)
  message(name, ": ", paste(vapply(parts, nrow, 1L), collapse = ", "), " rows")
}

# Postcodes with a leading zero, a busy one, and the last. The historic total and the last
# two months are kept, and the total is made to match. The hydro sheet has none of the three,
# so it keeps its first row.
sres <- function(x) {
  head <- which(grepl("postcode$", x[[1L]], ignore.case = TRUE))[1L]
  title <- as.character(unlist(x[head, ]))
  month <- grep("^[A-Z][a-z]{2} [0-9]{4}", title)
  keep <- sort(c(setdiff(seq_along(title), month), utils::tail(month, 2L)))
  rows <- which(x[[1L]] %in% c("0800", "2000", "3029"))
  y <- x[c(seq_len(head), if (length(rows) > 0L) rows else head + 1L), keep]
  total <- which(grepl("^Total", title[keep]))
  body <- seq_len(nrow(y)) > head
  y[body, total] <- as.character(Reduce(`+`, lapply(y[body, -c(1L, total)], function(v) as.numeric(gsub(",", "", v)))))
  y
}
book("sres-postcode-data-installations-2011-to-present-and-totals", "sres_installations.xlsx", pick = sres)
book("sres-postcode-data-capacity-2011-to-present-and-totals", "sres_capacity.xlsx", pick = sres)

book("greenhouse-and-energy-information-registered-corporation-2024-25", "corporate_2025.xlsx",
     pick = function(x) x[1:9, ])
book("greenhouse-and-energy-information-registered-corporation-2012-13-0", "corporate_2013.xlsx",
     pick = function(x) x[c(1:7, which(grepl("^Knauf", x[[1L]]))), ])

# Companies with all their power stations, among them the two partners that both report
# Callide C, and the grand totals.
book("greenhouse-and-energy-information-designated-generation-facility-2024-25", "electricity_2025.xlsx",
     pick = function(x) {
       mine <- c("ACCIONA ENERGY AUSTRALIA GLOBAL PTY LTD", "YATPOOL SOLAR FARM HOLDCO PTY LTD",
                 "C S ENERGY LIMITED", "IG POWER HOLDINGS LIMITED")
       x[c(1:4, which(x[[1L]] %in% mine), which(grepl("Total$", x[[1L]]))), ]
     })

# Some facilities that are only listed because they can earn credits, and some with a
# trade-exposed baseline.
book("baselines-and-emissions-table-2024-25-0", "safeguard_2025.xlsx", sheets = 1L, pick = function(x) {
  head <- which(apply(x, 1L, function(r) any(r %in% "Facility name")))[1L]
  line <- apply(x, 1L, paste, collapse = " ")
  notes <- which(grepl("58B", line) & seq_along(line) > head + 5L)
  x[sort(unique(c(seq_len(head + 5L), utils::head(notes, 2L), which(grepl("Whyalla|Yarwun", line))))), ]
})
