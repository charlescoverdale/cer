# Data frames that know which file they came from.

# `file` is what cer_file() returns, or a list with the same `url`,
# `retrieved` and `sha256`.
new_cer_tbl <- function(df, file, title, licence = CER_LICENCE) {
  rownames(df) <- NULL
  attr(df, "cer_title") <- title
  attr(df, "cer_source") <- file$url
  attr(df, "cer_licence") <- licence
  attr(df, "cer_retrieved") <- file$retrieved
  attr(df, "cer_sha256") <- file$sha256
  attr(df, "cer_snapshot_date") <- cer_snapshot_str()
  class(df) <- unique(c("cer_tbl", class(df)))
  df
}

#' Print a cer_tbl
#'
#' The package's functions return data frames of class `cer_tbl`, which print
#' with where the data came from: the address of the file, its licence, when it
#' was downloaded and the start of its SHA-256 digest. In every other way they
#' are ordinary data frames. A selection of rows keeps the header; most other
#' operations drop it.
#'
#' @param x A `cer_tbl`.
#' @param ... Passed on to the method for data frames.
#' @return `x`, invisibly.
#' @export
#' @examples
#' cer_accu_methods(in_force = TRUE)[1:3, c("method", "year")]
print.cer_tbl <- function(x, ...) {
  line <- function(label, value) {
    if (length(value) == 1L && !is.na(value) && nzchar(value)) {
      cat("# ", formatC(label, width = -11), value, "\n", sep = "")
    }
  }
  retrieved <- attr(x, "cer_retrieved")
  sha <- attr(x, "cer_sha256")
  if (!is.null(attr(x, "cer_title"))) {
    line("Title:", attr(x, "cer_title"))
    line("Source:", attr(x, "cer_source"))
    line("Licence:", attr(x, "cer_licence"))
    line("Retrieved:", if (!is.null(retrieved)) format(retrieved, "%Y-%m-%d"))
    line("Snapshot:", attr(x, "cer_snapshot_date"))
    line("SHA-256:", if (length(sha) == 1L && !is.na(sha)) paste0(substr(sha, 1L, 16L), "..."))
    line("Size:", sprintf("%s rows, %d columns", format(nrow(x), big.mark = ","), ncol(x)))
    cat("\n")
  }
  y <- x
  class(y) <- setdiff(class(y), "cer_tbl")
  print(y, ...)
  invisible(x)
}

# --- Tables that come with the package ---------------------------------------

# Where each one came from and when it was built. Written by data-raw/, never
# by hand.
bundled_path <- function(name) {
  path <- system.file("extdata", name, package = "cer")
  if (!nzchar(path)) {
    cli::cli_abort("The package's {.file {name}} is missing. Reinstall {.pkg cer}.", call = NULL)
  }
  path
}

bundled_read <- function(name) {
  utils::read.csv(bundled_path(name), colClasses = "character", check.names = FALSE,
                  na.strings = "", encoding = "UTF-8")
}

bundled_tbl <- function(df, name) {
  about <- bundled_read("sources.csv")
  about <- about[about$file == name, ]
  new_cer_tbl(df, list(url = about$url, retrieved = as.Date(about$built), sha256 = about$sha256), about$title)
}

# Used by the scripts in data-raw/.
bundled_stamp <- function(name, url, title, sha256 = NA_character_) {
  path <- file.path("inst", "extdata", "sources.csv")
  row <- data.frame(file = name, title = title, url = url, built = format(Sys.Date()), sha256 = sha256)
  if (file.exists(path)) {
    old <- utils::read.csv(path, colClasses = "character", na.strings = "")
    row <- rbind(old[old$file != name, ], row)
  }
  utils::write.csv(row[order(row$file), ], path, row.names = FALSE, na = "")
}
