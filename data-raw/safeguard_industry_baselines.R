# Build inst/extdata/safeguard_industry_baselines.csv from Schedule 1 of the
# National Greenhouse and Energy Reporting (Safeguard Mechanism) Rule 2015
# (F2015L01637).
#
# Each section of Schedule 1 sets out one production variable. Every section is
# accounted for: it has a number, or it is listed below as having none. The
# script stops if one is left over, so an amendment cannot be missed.
#
# Rscript data-raw/safeguard_industry_baselines.R

devtools::load_all(quiet = TRUE)

latest <- "https://www.legislation.gov.au/F2015L01637/latest/text"
page <- paste(readLines(latest, warn = FALSE), collapse = "\n")
rel <- regmatches(page, regexpr(
  "F2015L01637/[0-9-]+/[0-9-]+/text/original/epub/OEBPS/document_1/document_1\\.html", page
))
stopifnot(length(rel) == 1L)
compilation <- sub("F2015L01637/([0-9-]+)/.*", "\\1", rel)
message("Using the compilation of ", compilation)

doc <- xml2::read_html(paste0("https://www.legislation.gov.au/", rel))
node <- xml2::xml_find_all(doc, "//p | //li")
class <- xml2::xml_attr(node, "class")
text <- xml2::xml_text(node)
# Non-breaking spaces and hyphens, dashes and minus signs to plain ones.
text <- gsub("[\\s\u00a0]+", " ", text, perl = TRUE)
text <- trimws(gsub("[\u2010-\u2015\u2212]", "-", text))

is <- function(k) !is.na(class) & class == k
start <- which(is("ActHead1") & grepl("^Schedule 1", text))
end <- which(is("ActHead1") & grepl("^Schedule 2", text))
stopifnot(length(start) == 1L, length(end) == 1L)
heads <- which(is("ActHead5"))
heads <- heads[heads > start & heads < end]

read_section <- function(i) {
  last <- c(heads[-1L] - 1L, end - 1L)[match(i, heads)]
  body <- gsub("\u00d7", "x", paste(text[(i + 1L):last], collapse = " "))
  # Electricity is per megawatt hour generated or exported, set out as (a) and
  # (b), with one number for both.
  body <- sub("(intensity is [0-9.]+ t CO2-e): \\(a\\) if .{0,60}?-per megawatt hour of electricity generated; and \\(b\\) if .{0,60}?-per megawatt hour of electricity exported from the facility",
              "\\1 per megawatt hour of electricity generated, or exported from the facility where subsection (1)(b) applies", body, perl = TRUE)
  number <- "([0-9.]+(?: x 10 ?- ?[0-9]+)?|zero)"
  m <- regmatches(body, gregexpr(
    paste0("[Tt]he default emissions intensity is ", number, " t CO2-e per ([^.;]+)"),
    body, perl = TRUE
  ))[[1L]]
  value <- sub(paste0(".*?intensity is ", number, " t CO2.*"), "\\1", m, perl = TRUE)
  value <- sub("^zero$", "0", gsub(" ", "", sub(" x 10", "e", value)))
  data.frame(
    section = sub(" .*", "", text[i]),
    production_variable = sub("^[^ ]+ ", "", text[i]),
    n = length(m),
    default_emissions_intensity = if (length(m) == 1L) as.numeric(value) else NA_real_,
    unit = if (length(m) == 1L) paste("t CO2-e per", trimws(sub(".*? t CO2-e per ", "", m, perl = TRUE))) else NA,
    why = if (length(m) == 1L) NA else if (grepl("default emissions intensity .{0,60}yet to be calculated", body)) {
      "not set yet"
    } else if (!grepl("default emissions intensity", body)) {
      paste("no default mentioned:", substr(body, 1L, 400L))
    } else {
      sub(".*?([^.]{0,60}default emissions intensity.{0,250}).*", "\\1", body, perl = TRUE)
    }
  )
}
all <- do.call(rbind, lapply(heads, read_section))

# Sections looked at and left out, with the reason.
left_out <- all[is.na(all$default_emissions_intensity), ]
print(left_out[c("section", "production_variable", "n", "why")], right = FALSE)
if (!interactive() && !identical(commandArgs(TRUE), "write")) {
  stop("Look at the sections above. If each has a good reason, run this again with 'write'.")
}

out <- all[!is.na(all$default_emissions_intensity), c("section", "production_variable", "default_emissions_intensity", "unit")]
out$source <- sprintf("Safeguard Mechanism Rule 2015, Schedule 1, section %s (compilation %s)",
                      out$section, compilation)
stopifnot(!anyDuplicated(out$section), nrow(out) >= 81L)
utils::write.csv(out, "inst/extdata/safeguard_industry_baselines.csv", row.names = FALSE)
bundled_stamp("safeguard_industry_baselines.csv", latest,
              sprintf("Safeguard Mechanism default emissions intensities (Schedule 1, compilation of %s)", compilation))
message(nrow(out), " of ", nrow(all), " production variables have a default")
