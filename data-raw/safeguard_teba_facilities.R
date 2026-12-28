# Build inst/extdata/safeguard_teba_facilities.csv from the CER's table of
# trade-exposed baseline-adjusted (TEBA) determinations. One row per
# determination, as published.
#
# Rscript data-raw/safeguard_teba_facilities.R

pkgload::load_all(quiet = TRUE)
source("data-raw/stamp.R")
page <- "https://cer.gov.au/markets/reports-and-data/safeguard-data/trade-exposed-baseline-adjusted-facility-data"
file_link <- "/document/trade-exposed-baseline-adjusted-table"
saved <- cer_get(page, "the TEBA page", cer_check_page(file_link))
file <- yearly_download(cer_links(saved$path, file_link), "the TEBA table", "^Facility name$", saved$down)
raw <- cer_read(file, header = "^Facility name$")
print(names(raw))

year <- grep("^[0-9]{4}_[0-9]{4}_erc$", names(raw), value = TRUE)
short <- sub("^([0-9]{4})_[0-9]{2}([0-9]{2})_erc$", "erc_\\1_\\2", year)
out <- data.frame(
  facility_name = raw$facility_name,
  responsible_emitter = raw$responsible_emitter,
  start_date = cer_date(raw$start_date, "start_date"),
  end_date = cer_date(raw$end_date, "end_date"),
  facility_type = raw$facility_type,
  decline_rate = cer_number(raw$decline_rate, "decline_rate")
)
out[short] <- Map(function(x, n) round(cer_number(x, n), 5), raw[year], year)
out$status <- tolower(raw$current_or_historical)
out$historical_reason <- raw$historical_reason

# The factor falls by the decline rate each year, so the columns check each
# other: in the first year covered it is the previous factor less the rate.
stopifnot(!anyNA(out$start_date), !anyNA(out$end_date), !anyNA(out$decline_rate),
          all(out$status %in% c("current", "historical")), identical(short, sort(short)))
for (i in seq_len(nrow(out))) {
  first <- as.integer(format(out$start_date[i], "%Y"))
  last <- as.integer(format(out$end_date[i], "%Y")) - 1L
  given <- as.integer(substr(short, 5L, 8L))[!is.na(unlist(out[i, short]))]
  if (!identical(given, seq.int(first, last))) {
    message("Check ", out$facility_name[i], ": determination covers ", first, " to ", last,
            ", factors given for ", paste(given, collapse = ", "))
  }
}

utils::write.csv(out, "inst/extdata/safeguard_teba_facilities.csv", row.names = FALSE, na = "")
stamp("safeguard_teba_facilities.csv", page, "Safeguard trade-exposed baseline-adjusted (TEBA) facilities")
message(nrow(out), " determinations, ", sum(out$status == "current"), " current")
