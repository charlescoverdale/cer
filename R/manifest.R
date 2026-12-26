# The session manifest: which files were used, exactly.

# Called by cer_file() each time a data function reads a file.
cer_manifest_add <- function(file) {
  .cer_env$manifest[[file$url]] <- data.frame(
    url = file$url, title = file$title, licence = CER_LICENCE, sha256 = file$sha256,
    size_bytes = file.size(file$path),
    retrieved = format(file$retrieved, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    snapshot_date = cer_snapshot_str(),
    r_version = as.character(getRversion()),
    cer_version = as.character(utils::packageVersion("cer"))
  )
  invisible(NULL)
}

#' The files used in this session
#'
#' Every file that a function of this package has read since R was started, or
#' since [cer_manifest_clear()]. A file read several times is listed once.
#'
#' The Regulator overwrites most of its files without keeping old versions, so
#' an address alone does not say which data were used. The SHA-256 digest does:
#' two files with the same digest are the same file. Keep the files themselves
#' if you will need them again: [cer_cache_info()] says where they are.
#'
#' @param format `"df"` for a data frame (the default), `"yaml"` or `"json"`
#'   for text. JSON needs the jsonlite package.
#' @return One row or entry per file: `url`, `title`, `licence`, `sha256`,
#'   `size_bytes`, `retrieved` (when it was downloaded, in UTC),
#'   `snapshot_date` (see [cer_snapshot()]), `r_version` and `cer_version`.
#' @family reproducibility
#' @export
#' @examples
#' cer_manifest()
cer_manifest <- function(format = c("df", "yaml", "json")) {
  format <- match.arg(format)
  rows <- .cer_env$manifest
  if (length(rows) == 0L) {
    df <- data.frame(url = character(), title = character(), licence = character(),
                     sha256 = character(), size_bytes = numeric(), retrieved = character(),
                     snapshot_date = character(), r_version = character(), cer_version = character())
  } else {
    df <- do.call(rbind, unname(rows))
  }
  switch(format,
    df = df,
    yaml = cer_to_yaml(df),
    json = {
      need_package("jsonlite", "The JSON form")
      as.character(jsonlite::toJSON(df, pretty = TRUE, na = "null", digits = NA))
    }
  )
}

#' Forget the files used so far
#'
#' Empties [cer_manifest()]. Downloaded files stay where they are: to delete
#' those, use [cer_clear_cache()].
#'
#' @return `NULL`, invisibly.
#' @family reproducibility
#' @export
#' @examples
#' cer_manifest_clear()
cer_manifest_clear <- function() {
  .cer_env$manifest <- list()
  invisible(NULL)
}

#' Save the session manifest
#'
#' @param path The file to write. It is replaced if it exists.
#' @param format `"csv"`, `"yaml"` or `"json"`, or `"auto"` (the default) to go
#'   by the end of the file name.
#' @return The full path of the file, invisibly.
#' @family reproducibility
#' @export
#' @examples
#' path <- tempfile(fileext = ".csv")
#' cer_manifest_write(path)
#' unlink(path)
cer_manifest_write <- function(path, format = c("auto", "csv", "yaml", "json")) {
  format <- match.arg(format)
  if (format == "auto") {
    ext <- tolower(tools::file_ext(path))
    format <- switch(ext, csv = "csv", yaml = , yml = "yaml", json = "json", {
      cli::cli_abort(c("Cannot tell the format from {.file {basename(path)}}.",
                       "i" = "End the name in .csv, .yaml or .json, or use {.arg format}."), call = NULL)
    })
  }
  if (format == "csv") {
    utils::write.csv(cer_manifest(), path, row.names = FALSE, na = "")
  } else {
    writeLines(cer_manifest(format), path, useBytes = TRUE)
  }
  invisible(normalizePath(path))
}

# Text goes in double quotes, with quotes and backslashes escaped, which is
# valid YAML whatever it contains.
cer_to_yaml <- function(df) {
  if (nrow(df) == 0L) return("[]")
  value <- function(v) {
    if (is.na(v)) return("null")
    if (is.numeric(v)) return(format(v, scientific = FALSE, trim = TRUE))
    paste0("\"", gsub("([\"\\\\])", "\\\\\\1", v), "\"")
  }
  entry <- vapply(seq_len(nrow(df)), function(i) {
    lines <- paste0(names(df), ": ", vapply(df, function(column) value(column[i]), ""))
    paste0(rep(c("- ", "  "), c(1L, length(lines) - 1L)), lines, collapse = "\n")
  }, "")
  paste(entry, collapse = "\n")
}

need_package <- function(package, what) {
  if (!requireNamespace(package, quietly = TRUE)) {
    cli::cli_abort("{what} needs the {.pkg {package}} package.", call = NULL)
  }
}

#' SHA-256 digest of a file
#'
#' @param file Path of a file.
#' @return The digest as 64 characters, or `NA` if there is no such file.
#' @family reproducibility
#' @export
#' @examples
#' path <- tempfile()
#' writeBin(charToRaw("abc"), path)
#' cer_sha256(path)
#' unlink(path)
cer_sha256 <- function(file) {
  if (!is.character(file) || length(file) != 1L || is.na(file)) {
    cli::cli_abort("{.arg file} must be the path of one file.", call = NULL)
  }
  if (!file.exists(file)) return(NA_character_)
  cli::hash_file_sha256(file)
}
