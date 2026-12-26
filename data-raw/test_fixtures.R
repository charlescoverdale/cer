# Builds the small files in tests/testthat/fixtures/ from the Clean Energy
# Regulator's own, so that the tests read what the Regulator really sends: the
# same titles, notes, headings, encodings and odd cells, with a few rows each.
#
#   Rscript data-raw/test_fixtures.R
#
# The Regulator's files are licensed under CC BY 4.0. writexl is only needed
# here.

suppressMessages(devtools::load_all(quiet = TRUE))
out <- "tests/testthat/fixtures"
address <- function(slug) paste0("https://cer.gov.au/document/", slug)
sheet_of <- function(path, sheet) as.data.frame(suppressMessages(readxl::read_excel(
  path, sheet, col_names = FALSE, col_types = "text", .name_repair = "minimal")))

# Rows of a text file, in the file's own encoding.
text_rows <- function(slug, name, keep) {
  file <- cer_file(address(slug), slug)
  bytes <- readBin(file$path, "raw", file.size(file$path))
  raw <- utils::read.csv(text = cer_read_text(file$path), header = FALSE, colClasses = "character",
                         na.strings = character(0))
  rows <- c(1L, 1L + which(keep(stats::setNames(raw[-1L, ], cer_clean_names(unlist(raw[1L, ]))))))
  con <- textConnection("text", "w", local = TRUE)
  utils::write.table(raw[rows, ], con, sep = ",", row.names = FALSE, col.names = FALSE, qmethod = "double")
  close(con)
  text <- paste0(text, "\r\n", collapse = "")
  if (!validUTF8(rawToChar(bytes[bytes != as.raw(0)]))) {
    writeBin(iconv(enc2utf8(text), "UTF-8", "CP1252", toRaw = TRUE)[[1L]], file.path(out, name))
  } else {
    writeBin(charToRaw(enc2utf8(text)), file.path(out, name))
  }
  message(name, ": ", length(rows) - 1L, " rows")
}

# Rows and columns of the sheets of a workbook.
book_rows <- function(slug, name, sheets = NULL, pick) {
  file <- cer_file(address(slug), slug)
  if (is.null(sheets)) sheets <- readxl::excel_sheets(file$path)
  parts <- lapply(stats::setNames(sheets, sheets), function(s) {
    x <- pick(sheet_of(file$path, s), s)
    names(x) <- paste0("c", seq_along(x))
    x
  })
  writexl::write_xlsx(parts, file.path(out, name), col_names = FALSE)
  message(name, ": ", paste(vapply(parts, nrow, 1L), collapse = ", "), " rows")
}

projects <- c(
  "ERF212525",  # a letter outside ASCII in the name
  "ERF101930", "ERF157317", "EOP100182"
)
text_rows("accu-scheme-project-register-0", "register.csv", function(d) {
  id <- d$project_id
  first <- function(test) id[which(test)[1L]]
  revoked <- d$project_revoked == "Yes"
  back <- suppressWarnings(as.numeric(gsub(",", "", d$total_number_of_kaccus_units_relinquished)))
  want <- c(projects,
            first(grepl("Human-Induced", d$method) & !revoked), first(grepl("Avoided Deforestation", d$method)),
            first(grepl("Carbon Capture", d$method)), first(grepl("Native Tree Species", d$method)),
            first(grepl("Nation Wide", d$project_location)), first(grepl(",", d$project_location)),
            first(revoked), first(!is.na(back) & back > 0), first(grepl("Savanna.*2026", d$method)))
  id %in% want
})
text_rows("carbon-abatement-contract-register-0", "contracts.csv", function(d) {
  seq_len(nrow(d)) %in% c(1:5, which(d$contract_status == "Lapsed")[1L], which(d$auction_date == "Mar-23")[1:2])
})
text_rows("historical-accredited-power-stations-and-projects-0", "stations_past.csv", function(d) {
  seq_len(nrow(d)) %in% c(1:5, which(d$fuel_source_s == "Solar")[1:2], nrow(d))
})
text_rows("power-stations-and-projects-accredited", "stations_new.csv", function(d) seq_len(nrow(d)) <= 3L)

# Postcodes with a leading zero, a busy one, and the last. The historic total
# and the last two months are kept, and the total is made to match.
sres <- function(x, sheet) {
  head <- which(grepl("postcode$", x[[1L]], ignore.case = TRUE))[1L]
  title <- as.character(unlist(x[head, ]))
  month <- grep("^[A-Z][a-z]{2} [0-9]{4}", title)
  keep <- c(setdiff(seq_along(title), month), utils::tail(month, 2L))
  keep <- sort(keep)
  rows <- which(x[[1L]] %in% c("0800", "2000", "3029"))
  y <- x[c(seq_len(head), rows), keep]
  total <- which(grepl("^Total", title[keep]))
  number <- function(v) as.numeric(gsub(",", "", v))
  body <- seq_len(nrow(y)) > head
  y[body, total] <- as.character(Reduce(`+`, lapply(y[body, -c(1L, total)], number)))
  y
}
book_rows("sres-postcode-data-installations-2011-to-present-and-totals", "sres_installations.xlsx", pick = sres)
book_rows("sres-postcode-data-capacity-2011-to-present-and-totals", "sres_capacity.xlsx", pick = sres)

top <- function(n) function(x, sheet) x[seq_len(4L + n), ]
book_rows("greenhouse-and-energy-information-registered-corporation-2024-25", "corporate_2025.xlsx", pick = top(5L))
book_rows("greenhouse-and-energy-information-registered-corporation-2012-13-0", "corporate_2013.xlsx", pick = function(x, sheet) {
  x[c(1:7, which(grepl("^Knauf", x[[1L]]))), ]
})
book_rows("market-based-scope-2-emissions-information-registered-corporation-2024-25", "market_2025.xlsx",
          pick = function(x, sheet) {
            head <- which(x[[1L]] == "Organisation name")
            main <- as.data.frame(cer_nger_corporate(2025))$identifying_details[1:5]
            here <- which(nger_id(x[[2L]]) %in% main)
            x[c(seq_len(head), here), ]
          })

# Two companies with all their power stations, and the grand totals.
book_rows("greenhouse-and-energy-information-designated-generation-facility-2024-25", "electricity_2025.xlsx",
          pick = function(x, sheet) {
            mine <- c("ACCIONA ENERGY AUSTRALIA GLOBAL PTY LTD", "YATPOOL SOLAR FARM HOLDCO PTY LTD")
            x[c(1:4, which(x[[1L]] %in% mine), which(grepl("Total$", x[[1L]]))), ]
          })
safeguard <- function(x, sheet) {
  head <- which(apply(x, 1L, function(r) any(r %in% "Facility name")))[1L]
  notes <- which(grepl("58B", apply(x, 1L, paste, collapse = " ")) & seq_len(nrow(x)) > head)
  teba <- which(grepl("Whyalla|Yarwun", apply(x, 1L, paste, collapse = " ")))
  x[sort(unique(c(seq_len(head + 5L), utils::head(notes[notes > head + 5L], 2L), teba))), ]
}
book_rows("baselines-and-emissions-table-2024-25-0", "safeguard_2025.xlsx", sheets = 1L, pick = safeguard)

# A picture, small numbers given as "<0.1", a remark under the table, and weeks.
book_rows("qcmr-data-workbook-september-quarter-2026", "qcmr_2026q3.xlsx",
          sheets = c("Contents", "Figure 1.1", "Figure 1.3", "Figure 1.6", "Figure A.2"),
          pick = function(x, sheet) {
            if (ncol(x) == 0L) x <- data.frame(a = NA_character_)
            if (sheet == "Figure 1.1") x <- x[c(1:5, which(x[[1L]] %in% c("2025", "2026")), which(grepl("^About", x[[1L]]))), ]
            x[rowSums(!is.na(x)) > 0L | sheet == "Figure 1.3", , drop = FALSE]
          })
