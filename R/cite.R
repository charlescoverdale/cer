#' Cite a table or a file of the Clean Energy Regulator
#'
#' @param x A table from this package, or the address of a file or page.
#' @param style `"text"` (the default), `"bibtex"` or `"apa"`.
#' @param doi The DOI of a copy you have deposited, for example with
#'   [cer_deposit_zenodo()]. Leave it out if there is none.
#'
#' @return Text. For a table it gives the day the file was downloaded, the
#'   start of its SHA-256 digest, and the date set with [cer_snapshot()] if
#'   any. For an address it gives today's date as the day of access.
#' @family reproducibility
#' @export
#' @examples
#' cer_cite(cer_accu_methods())
#' cer_cite("https://cer.gov.au/schemes/safeguard-mechanism", style = "apa")
cer_cite <- function(x, style = c("text", "bibtex", "apa"), doi = NULL) {
  style <- match.arg(style)
  if (inherits(x, "cer_tbl") && !is.null(attr(x, "cer_source"))) {
    src <- attr(x, "cer_source")
    title <- attr(x, "cer_title")
    licence <- attr(x, "cer_licence")
    date <- as.Date(attr(x, "cer_retrieved"))
    sha <- attr(x, "cer_sha256")
    snap <- attr(x, "cer_snapshot_date")
  } else if (is.character(x) && length(x) == 1L && grepl("^https?://", x)) {
    src <- x
    title <- sub("^https?://[^/]*/*", "", sub("/+$", "", x))
    title <- if (nzchar(title)) basename(title) else x
    licence <- NULL
    date <- Sys.Date()
    sha <- snap <- NA_character_
  } else {
    cli::cli_abort(c("{.arg x} must be a table from this package or a web address.",
                     "i" = "Joining, sorting or selecting columns drops the source. Cite the original table."),
                   call = NULL)
  }
  if (!is.null(doi) && !(is.character(doi) && length(doi) == 1L && grepl("^10\\.[0-9]{4,}/[^[:space:]]+$", doi))) {
    cli::cli_abort("{.arg doi} must look like {.val 10.5281/zenodo.1234567}, without the address in front.",
                   call = NULL)
  }
  author <- if (grepl("legislation.gov.au", src, fixed = TRUE)) "Australian Government" else "Clean Energy Regulator"
  day <- format(date, "%Y-%m-%d")
  sha <- if (length(sha) == 1L && !is.na(sha)) paste0("SHA-256 ", substr(sha, 1L, 16L))
  snap <- if (length(snap) == 1L && !is.na(snap)) paste("Snapshot", snap)
  licence <- if (!is.null(licence)) paste("Licensed under", licence)

  switch(style,
    text = paste0(paste(c(
      author, title, sprintf("Retrieved %s from %s", day, src), licence, snap, sha,
      if (!is.null(doi)) paste0("https://doi.org/", doi)
    ), collapse = ". "), "."),
    # The Regulator's files carry no year of publication.
    apa = paste0(
      author, ". (n.d.). ", title, " [Data set]. Retrieved ", format(date, "%Y-%m-%d"), ", from ", src,
      if (!is.null(doi)) paste0(". https://doi.org/", doi)
    ),
    bibtex = {
      field <- c(author = sprintf("{%s}", author), title = sprintf("{%s}", bibtex_text(title)),
                 note = paste(c(paste("Retrieved", day), licence, snap, sha), collapse = "; "),
                 url = src, urldate = day, doi = doi)
      key <- paste0("cer_", cer_clean_names(title), "_", gsub("-", "", day))
      paste0("@misc{", key, ",\n", paste0("  ", names(field), " = {", field, "}", collapse = ",\n"), "\n}")
    }
  )
}

bibtex_text <- function(x) gsub("([&%$#_])", "\\\\\\1", x)
