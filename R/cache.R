cer_cache_dir <- function() {
  dir <- getOption("cer.cache_dir", default = tools::R_user_dir("cer", "cache"))
  if (!dir.exists(dir)) dir.create(dir, recursive = TRUE)
  dir
}

# The files in the cache folder that this package wrote. The standard folder is
# the package's own, so everything in it counts. One the user chose may hold
# their own work, so there only the names this package gives count: "cer_" and
# an MD5 digest, a download that was interrupted, and the names used up to
# version 0.2.1.
cer_cache_files <- function(dir) {
  files <- list.files(dir, full.names = TRUE)
  if (is.null(getOption("cer.cache_dir"))) return(files[!dir.exists(files)])
  mine <- "^cer_[0-9a-f]{32}$|^cer_[0-9a-f]+\\.part$|^[0-9]{10}_[0-9]{4}(\\.[A-Za-z0-9]+)?(\\.sha256)?$"
  files[grepl(mine, basename(files)) & !dir.exists(files)]
}

#' Delete the files this package has downloaded
#'
#' Downloaded files are kept for a day and then downloaded again. Use this to
#' get the newest data now, or to free the space. Set another time, in hours,
#' with `options(cer.cache_ttl = 1)`, and another folder with
#' `options(cer.cache_dir = "data/cer")`.
#'
#' Only files that this package wrote are deleted. Anything else in the folder
#' is left alone.
#'
#' @return `NULL`, invisibly.
#' @family configuration
#' @export
#' @examples
#' op <- options(cer.cache_dir = file.path(tempdir(), "cer"))
#' cer_clear_cache()
#' options(op)
cer_clear_cache <- function() {
  dir <- cer_cache_dir()
  files <- cer_cache_files(dir)
  others <- length(list.files(dir)) - length(files)
  unlink(files)
  .cer_env$pages <- list()
  cli::cli_inform("Deleted {length(files)} downloaded file{?s} from {.path {dir}}.")
  if (others > 0L) cli::cli_inform("Left {others} other file{?s} or folder{?s} there alone.")
  invisible(NULL)
}

#' Files this package has downloaded
#'
#' @return A list: `dir` (the folder), `n_files`, `size_bytes`, `size_human`
#'   (the size as text) and `files`, a data frame with the `name`, `size_bytes`
#'   and `modified` time of each file, largest first.
#' @family configuration
#' @export
#' @examples
#' op <- options(cer.cache_dir = file.path(tempdir(), "cer"))
#' cer_cache_info()$n_files
#' options(op)
cer_cache_info <- function() {
  dir <- cer_cache_dir()
  paths <- cer_cache_files(dir)
  files <- data.frame(name = basename(paths), size_bytes = file.size(paths), modified = file.mtime(paths))
  files <- files[order(-files$size_bytes), , drop = FALSE]
  rownames(files) <- NULL
  total <- sum(files$size_bytes)
  list(dir = dir, n_files = nrow(files), size_bytes = total,
       size_human = format(structure(total, class = "object_size"), units = "auto"), files = files)
}
