#' ACCU projects in the columns of OffsetsDB
#'
#' OffsetsDB, by CarbonPlan, puts the projects of the large voluntary carbon
#' registries in one table. The function `co2_offsets_db()` of the
#' \CRANpkg{carbondata} package downloads it. It does not cover Australia. This
#' gives the ACCU Scheme's projects the same column names, so that the two can
#' be stacked.
#'
#' The names match but the categories do not: `project_type` is the Clean Energy
#' Regulator's grouping of methods (`"Vegetation"`, `"Waste"`), and `status` is
#' the one from [cer_accu_projects()].
#'
#' @param x Projects from [cer_accu_projects()].
#' @return A data frame with one row per project: `project_id`, `name`,
#'   `registry`, `proponent`, `project_type`, `status`, `country`, `listed_at`
#'   (when it was registered), `issued` and `retired`, and also `method_name`,
#'   which OffsetsDB does not have.
#'
#'   `retired` is missing. The register does not say which project the ACCUs
#'   that are surrendered or cancelled came from. ACCUs relinquished are
#'   something else: they are given back when carbon is lost or was credited by
#'   mistake.
#' @source The columns of OffsetsDB are listed at
#'   <https://github.com/carbonplan/offsets-db-data/blob/main/offsets_db_data/models.py>.
#' @family interop
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try(head(cer_to_carbondata(cer_accu_projects(state = "NT"))))
#' options(op)
#' }
cer_to_carbondata <- function(x) {
  need <- c("project_id", "project_name", "project_proponent", "method_name", "method_type",
            "status", "date_project_registered", "accus_total_units_issued")
  if (!is.data.frame(x) || !all(need %in% names(x))) {
    cli::cli_abort("{.arg x} must be projects from {.fn cer_accu_projects}.", call = NULL)
  }
  n <- nrow(x)
  data.frame(
    project_id = x$project_id, name = x$project_name, registry = rep("clean-energy-regulator", n),
    proponent = x$project_proponent, project_type = x$method_type, status = x$status,
    country = rep("Australia", n),
    listed_at = as.POSIXct(format(x$date_project_registered), tz = "UTC"),
    issued = x$accus_total_units_issued, retired = rep(NA_real_, n), method_name = x$method_name
  )
}
