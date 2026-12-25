# Cache management

#' @noRd
cer_cache_dir <- function() {
  d <- getOption("cer.cache_dir",
                 default = tools::R_user_dir("cer", "cache"))
  if (!dir.exists(d)) dir.create(d, recursive = TRUE)
  d
}

# The files in the cache folder that this package wrote. The default folder
# is the package's own. A folder set with options(cer.cache_dir = ) may also
# hold the user's work, so there only files with the names this package
# gives them count.
.cer_cache_files <- function(dir) {
  files <- list.files(dir, full.names = TRUE)
  own <- tools::R_user_dir("cer", "cache")
  if (normalizePath(dir, mustWork = FALSE) == normalizePath(own, mustWork = FALSE)) {
    return(files)
  }
  pattern <- "^[0-9]{10}_[0-9]{4}(\\.[A-Za-z0-9]+)?(\\.sha256)?$"
  files[grepl(pattern, basename(files)) & !dir.exists(files)]
}

# How many other files and folders are in the cache folder.
.cer_cache_others <- function(dir) {
  length(setdiff(list.files(dir), basename(.cer_cache_files(dir))))
}

#' Clear the cer cache
#'
#' Deletes all locally cached files. The next call to any data
#' function will re-download from the Clean Energy Regulator.
#'
#' In a folder set with `options(cer.cache_dir = )`, only files that cer
#' downloaded are deleted. Anything else there is left alone.
#'
#' @return Invisibly returns `NULL`.
#' @family configuration
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = file.path(tempdir(), "cer"))
#' cer_clear_cache()
#' options(op)
#' }
cer_clear_cache <- function() {
  d <- cer_cache_dir()
  files <- .cer_cache_files(d)
  others <- .cer_cache_others(d)
  n <- length(files)
  if (n > 0L) unlink(files, recursive = TRUE)
  cli::cli_inform("Removed {n} cached file{?s} from {.path {d}}.")
  if (others > 0L) {
    cli::cli_inform("Left {others} other file{?s} or folder{?s} there alone.")
  }
  invisible(NULL)
}

#' Inspect the local cer cache
#'
#' Returns the cache directory, number of files, total size, and
#' a per-file summary. Useful for deciding whether to call
#' [cer_clear_cache()].
#'
#' @return A list with elements `dir`, `n_files`, `size_bytes`,
#'   `size_human`, and `files` (a data frame with `name`,
#'   `size_bytes`, `modified`).
#' @family configuration
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = file.path(tempdir(), "cer"))
#' cer_cache_info()
#' options(op)
#' }
cer_cache_info <- function() {
  d <- cer_cache_dir()
  empty <- data.frame(
    name = character(0L),
    size_bytes = numeric(0L),
    modified = as.POSIXct(character(0L)),
    stringsAsFactors = FALSE
  )
  paths <- .cer_cache_files(d)
  if (length(paths) == 0L) {
    return(list(dir = d, n_files = 0L, size_bytes = 0,
                size_human = "0 B", files = empty))
  }
  info <- file.info(paths)
  files <- data.frame(
    name = basename(paths),
    size_bytes = info$size,
    modified = info$mtime,
    stringsAsFactors = FALSE
  )
  files <- files[order(-files$size_bytes), , drop = FALSE]
  rownames(files) <- NULL
  total <- sum(files$size_bytes)
  list(dir = d, n_files = nrow(files), size_bytes = total,
       size_human = cer_format_bytes(total), files = files)
}
