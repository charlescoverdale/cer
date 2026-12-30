# Data frames that know which file they came from.

# `file` is what cer_get() returns, or a list with the same `url` and `retrieved`.
new_cer_tbl <- function(df, file, title) {
  rownames(df) <- NULL
  attr(df, "cer_title") <- title
  attr(df, "cer_source") <- file$url
  attr(df, "cer_licence") <- "CC BY 4.0"
  attr(df, "cer_retrieved") <- file$retrieved
  class(df) <- unique(c("cer_tbl", class(df)))
  df
}

#' Print a table with its source
#'
#' The package's functions return data frames of class `cer_tbl`, which print with
#' the address of their source, its licence and the date it was downloaded. In every
#' other way they are ordinary data frames. A selection of rows still prints with its
#' source. Tables stacked with `rbind()` print with the first source and the number of
#' others, and `attr(x, "cer_source")` has them all. Most other operations, such as
#' choosing columns, drop it.
#'
#' @param x A table from one of this package's functions.
#' @param ... Passed on to the method for data frames.
#' @return `x`, invisibly.
#' @export
#' @examples
#' head(cer_accu_methods(in_force = TRUE), 2)
print.cer_tbl <- function(x, ...) {
  if (!is.null(attr(x, "cer_title"))) {
    line <- function(label, value) cat("# ", formatC(label, width = -11), value, "\n", sep = "")
    line("Title:", attr(x, "cer_title"))
    urls <- attr(x, "cer_source")
    more <- length(urls) - 1L
    line("Source:", paste0(urls[1L], if (more > 0L) paste0(" and ", more, " more")))
    line("Licence:", attr(x, "cer_licence"))
    line("Retrieved:", paste(unique(range(format(attr(x, "cer_retrieved"), "%Y-%m-%d"))), collapse = " to "))
    line("Size:", sprintf("%s rows, %d columns", format(nrow(x), big.mark = ","), ncol(x)))
    cat("\n")
  }
  y <- x
  class(y) <- setdiff(class(y), "cer_tbl")
  print(y, ...)
  invisible(x)
}

# rbind() would leave the first table's title and address on top of all the rows.
#' @export
rbind.cer_tbl <- function(..., deparse.level = 1, make.row.names = TRUE,
                          stringsAsFactors = FALSE, factor.exclude = TRUE) {
  out    <- rbind.data.frame(..., make.row.names = make.row.names,
                             stringsAsFactors = stringsAsFactors,
                             factor.exclude = factor.exclude)
  tables <- Filter(length, list(...))
  titles <- lapply(tables, attr, "cer_title")
  if (any(vapply(titles, is.null, NA))) {
    # Rows that did not come from this package
    for (a in c("cer_title", "cer_source", "cer_licence", "cer_retrieved")) attr(out, a) <- NULL
    class(out) <- setdiff(class(out), "cer_tbl")
    return(out)
  }
  titles <- unique(unlist(titles))
  attr(out, "cer_title") <- if (length(titles) > 2L) {
    paste0(titles[1L], " and ", length(titles) - 1L, " other tables")
  } else {
    paste(titles, collapse = " + ")
  }
  attr(out, "cer_source") <- unique(unlist(lapply(tables, attr, "cer_source")))
  days <- unlist(lapply(tables, function(x) format(attr(x, "cer_retrieved"), "%Y-%m-%d")))
  attr(out, "cer_retrieved") <- as.Date(range(days))
  out
}

# --- Tables that come with the package ---------------------------------------

# Built by the scripts in data-raw/, never by hand. sources.csv says where each one
# came from and when.
bundled_read <- function(name) {
  path <- system.file("extdata", name, package = "cer")
  if (!nzchar(path)) {
    cli::cli_abort("The package's {.file {name}} is missing. Reinstall {.pkg cer}.", call = NULL)
  }
  utils::read.csv(path, colClasses = "character", check.names = FALSE, na.strings = "", encoding = "UTF-8")
}

bundled_tbl <- function(df, name) {
  about <- bundled_read("sources.csv")
  about <- about[about$file == name, ]
  new_cer_tbl(df, list(url = about$url, retrieved = as.Date(about$built)), about$title)
}
