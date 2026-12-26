#' Label a session with a date
#'
#' Records a date that is then written into the header of every table, into
#' [cer_manifest()] and into [cer_cite()]. Use it to say which edition of the
#' data an analysis is meant to be based on.
#'
#' It is only a label. It does not fetch the data as they were on that date:
#' the Regulator does not publish old versions of most files. To be able to
#' repeat an analysis, keep the files (see [cer_cache_info()]) and the
#' manifest.
#'
#' @param date A date, or text such as `"2026-04-24"`. `NULL` removes it. Leave
#'   it out to see the date set.
#' @return The date, or `NULL` if there is none. Invisibly when setting it.
#' @family reproducibility
#' @export
#' @examples
#' cer_snapshot("2026-04-24")
#' cer_snapshot()
#' cer_snapshot(NULL)
cer_snapshot <- function(date) {
  if (missing(date)) return(.cer_env$snapshot_date)
  .cer_env$snapshot_date <- cer_as_date(date, "date")
  invisible(.cer_env$snapshot_date)
}

cer_snapshot_str <- function() {
  if (is.null(.cer_env$snapshot_date)) NA_character_ else format(.cer_env$snapshot_date, "%Y-%m-%d")
}
