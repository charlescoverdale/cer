# Builds inst/extdata/accu_methods.csv: every method that has been made for the
# ACCU Scheme, with its dates and its address on the Federal Register of
# Legislation. Nothing here is typed in. Two sources:
#
#   1. The Federal Register's own service. A method is a legislative instrument
#      with "Methodology Determination" in its title. It gives the title, the
#      date it started, the date it was repealed and whether it is in force.
#   2. The CER's project register, which gives the method type ("Vegetation",
#      "Waste") of each project, and a link to the instrument.
#
# Run from the package folder: Rscript data-raw/build_accu_methods.R
# It stops if anything does not add up.

pkgload::load_all(quiet = TRUE)
source("data-raw/stamp.R")

fr <- httr2::request("https://api.prod.legislation.gov.au/v1/titles") |>
  httr2::req_url_query(
    `$filter` = "contains(name,'Methodology Determination') and contains(name,'Carbon')",
    `$top` = 400, `$count` = "true"
  ) |>
  httr2::req_timeout(60) |>
  httr2::req_perform() |>
  httr2::resp_body_json()
stopifnot(fr[["@odata.count"]] == length(fr$value))

starts <- function(title, status) {
  hit <- Filter(function(s) identical(s$status, status), title$statusHistory)
  if (length(hit) == 0L) NA_character_ else substr(hit[[1L]]$start, 1L, 10L)
}
methods <- do.call(rbind, lapply(fr$value, function(t) {
  data.frame(
    title = t$name, instrument = t$id, principal = t$isPrincipal,
    in_force = identical(t$status, "InForce"),
    commenced = starts(t, "InForce"), ended = starts(t, "Repealed")
  )
}))

# Leave out the instruments that only amend, vary or revoke a method.
methods <- methods[methods$principal &
  grepl("Methodology Determination [0-9]{4}$", methods$title) &
  !grepl("Variation|Amendment|Revocation|Repeal", methods$title), ]

# Some early methods were remade in the same year as "1.1" and "1.2".
version <- function(title) {
  found <- regmatches(title, regexec("[- ]([0-9]\\.[0-9])\\) *Methodology Determination", title))
  vapply(found, function(m) if (length(m) == 2L) m[2L] else NA_character_, "")
}

methods$method <- accu_method_name(methods$title)
methods$year <- as.integer(sub("^.* ", "", methods$title))
methods$version <- version(accu_plain_title(methods$title))
stopifnot(!anyNA(methods$commenced), is.na(methods$ended) == methods$in_force,
          !anyDuplicated(methods[c("method", "year", "version")]))

# The method type, from the CER's register. cer_accu_projects() cannot be used
# here, because it needs the table that this script builds.
p <- cer_read(cer_file(ACCU_REGISTER, "the ACCU project register", "^Project ID$"), "^Project ID$")
at <- accu_method_row(p$method, p$method_url, methods)
if (anyNA(at)) stop("Not on the Federal Register: ", toString(unique(p$method[is.na(at)])))
type <- tapply(p$method_type, at, function(x) paste(unique(x), collapse = "; "))
stopifnot(!grepl(";", type))
methods$method_type <- unname(type[as.character(seq_len(nrow(methods)))])
message(nrow(p), " projects use ", length(type), " of ", nrow(methods), " methods")

# A method that no project has used takes the type of its other versions.
for (i in which(is.na(methods$method_type))) {
  same <- methods$method_type[methods$method == methods$method[i]]
  same <- unique(same[!is.na(same)])
  if (length(same) == 1L) methods$method_type[i] <- same
}

# The register links each project to its method, sometimes to a compilation
# ("C") rather than the instrument ("L"). Where it is the instrument, the two
# sources must agree.
link <- sub("^.*/(F[0-9]{4}[LC][0-9]+).*$", "\\1", p$method_url)
direct <- grepl("^F[0-9]{4}L", link)
wrong <- unique(data.frame(link = link, instrument = methods$instrument[at])[direct & link != methods$instrument[at], ])
message(sum(direct), " projects link straight to an instrument; ", nrow(wrong), " to a different one")
if (nrow(wrong) > 0L) { print(wrong); stop("The registers disagree.") }

methods$source_url <- paste0("https://www.legislation.gov.au/", methods$instrument, "/latest/text")
methods <- methods[order(!methods$in_force, methods$method, -methods$year, -xtfrm(methods$version)),
                   c("method", "year", "version", "method_type", "in_force", "commenced", "ended",
                     "instrument", "title", "source_url")]
utils::write.csv(methods, "inst/extdata/accu_methods.csv", row.names = FALSE, na = "")
stamp("accu_methods.csv", "https://www.legislation.gov.au/", "ACCU Scheme methods on the Federal Register of Legislation")
print(methods[c("method", "year", "version", "method_type", "in_force", "commenced", "ended")], row.names = FALSE)
