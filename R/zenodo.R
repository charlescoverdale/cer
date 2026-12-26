# A draft deposit on Zenodo of the files used in a session.

#' Deposit the files used in this session on Zenodo
#'
#' The Regulator overwrites most of its files and keeps no old versions. A copy
#' on Zenodo, with its own DOI, lets others repeat an analysis on the same data.
#' This collects the files in [cer_manifest()], together with the manifest, and
#' can upload them as a draft.
#'
#' By default nothing is sent: look at the result first. With `upload = TRUE` it
#' makes a draft on Zenodo. A draft is private and can be deleted. You publish
#' it yourself, on Zenodo's website, and that cannot be undone.
#'
#' The Regulator's files are under CC BY 4.0, which allows this as long as it is
#' credited. The description does that.
#'
#' @param title,description The deposit's title and description. By default
#'   they say what the files are and when they were downloaded.
#' @param creators Who is making the deposit, as a list of lists: each has a
#'   `name` ("Family name, Given names") and may have an `affiliation` and an
#'   `orcid`. Needed for an upload.
#' @param keywords Keywords, as text.
#' @param upload `TRUE` to make the draft. `FALSE` (the default) only prepares
#'   it.
#' @param sandbox `TRUE` to use Zenodo's test site, which has its own accounts
#'   and tokens.
#' @param token A Zenodo access token that may write deposits. By default it is
#'   read from the environment variable `ZENODO_TOKEN`, or
#'   `ZENODO_SANDBOX_TOKEN` with `sandbox = TRUE`.
#'
#' @return Invisibly, a list: `payload` (what Zenodo is told about the deposit)
#'   and `files`, a data frame with the `path` of each file and its `name` in
#'   the deposit. After an upload also `deposit_id`, `doi` (reserved, and in use
#'   once you publish) and `url`, the address of the draft.
#' @source Zenodo's interface: <https://developers.zenodo.org/>.
#' @family reproducibility
#' @export
#' @examples
#' \donttest{
#' op <- options(cer.cache_dir = tempdir())
#' try({
#'   cer_accu_contracts()
#'   d <- cer_deposit_zenodo(creators = list(list(name = "Coverdale, Charles")))
#'   d$files$name
#' })
#' options(op)
#' }
cer_deposit_zenodo <- function(title = NULL, description = NULL, creators = NULL,
                               keywords = c("Clean Energy Regulator", "Australia", "carbon markets"),
                               upload = FALSE, sandbox = FALSE, token = NULL) {
  if (!isTRUE(upload) && !isFALSE(upload)) cli::cli_abort("{.arg upload} must be TRUE or FALSE.", call = NULL)
  if (!isTRUE(sandbox) && !isFALSE(sandbox)) cli::cli_abort("{.arg sandbox} must be TRUE or FALSE.", call = NULL)
  used <- cer_manifest()
  if (nrow(used) == 0L) {
    cli::cli_abort(c("No files have been read in this session, so there is nothing to deposit.",
                     "i" = "Get some data first, for example with {.run cer::cer_accu_projects()}."), call = NULL)
  }
  if (!is.null(creators) || upload) check_creators(creators)
  files <- zenodo_files(used)

  days <- range(substr(used$retrieved, 1L, 10L))
  days <- if (days[1L] == days[2L]) days[1L] else paste(days, collapse = " to ")
  if (is.null(title)) title <- paste0("Australian Clean Energy Regulator data, downloaded ", days)
  if (is.null(description)) {
    description <- paste0(
      "Files published by the Australian Clean Energy Regulator, as downloaded ", days, ": ",
      paste(unique(sub("^the ", "", used$title)), collapse = "; "),
      ". Source: Clean Energy Regulator, licensed under CC BY 4.0. The manifest gives the address, ",
      "time of download and SHA-256 digest of each file. Collected with the R package cer, version ",
      utils::packageVersion("cer"), "."
    )
  }
  payload <- list(metadata = list(
    title = title, upload_type = "dataset", description = description,
    creators = creators, keywords = as.list(keywords),
    access_right = "open", license = "cc-by-4.0",
    related_identifiers = lapply(used$url, function(u) list(identifier = u, relation = "isDerivedFrom")),
    prereserve_doi = TRUE
  ))
  out <- list(payload = payload, files = files)
  if (!upload) {
    cli::cli_inform(c("v" = "Ready to deposit {nrow(files)} file{?s}. Nothing has been sent.",
                      "i" = "To make a draft on Zenodo, use {.code upload = TRUE}."))
    return(invisible(out))
  }

  variable <- if (sandbox) "ZENODO_SANDBOX_TOKEN" else "ZENODO_TOKEN"
  if (is.null(token)) token <- Sys.getenv(variable)
  if (!is.character(token) || length(token) != 1L || is.na(token) || !nzchar(token)) {
    cli::cli_abort(c("Zenodo needs an access token.",
                     "i" = "Set the environment variable {.envvar {variable}}, or use {.arg token}."), call = NULL)
  }
  site <- if (sandbox) "https://sandbox.zenodo.org" else "https://zenodo.org"
  draft <- httr2::request(paste0(site, "/api/deposit/depositions")) |>
    httr2::req_body_json(payload) |>
    zenodo_perform(token, "make the draft")
  draft <- httr2::resp_body_json(draft)
  out$deposit_id <- draft$id
  out$doi <- draft$metadata$prereserve_doi$doi
  out$url <- draft$links$html

  for (i in seq_len(nrow(files))) {
    sent <- tryCatch(
      httr2::request(draft$links$bucket) |>
        httr2::req_url_path_append(files$name[i]) |>
        httr2::req_method("PUT") |>
        httr2::req_body_file(files$path[i], type = "application/octet-stream") |>
        zenodo_perform(token, paste("upload", files$name[i])),
      error = function(e) {
        cli::cli_abort(c("The draft was made, but not all files were uploaded ({i - 1} of {nrow(files)}).",
                         "x" = "{first_line(conditionMessage(e))}",
                         "i" = "Finish it or delete it at {.url {out$url}}."), call = NULL)
      }
    )
  }
  cli::cli_inform(c("v" = "Made a draft on Zenodo with {nrow(files)} file{?s}. It is not public.",
                    "i" = "Check it and publish it at {.url {out$url}}.",
                    "i" = "Its DOI will be {.val {out$doi}}."))
  invisible(out)
}

check_creators <- function(creators) {
  ok <- is.list(creators) && length(creators) > 0L && all(vapply(creators, function(x) {
    is.list(x) && is.character(x$name) && length(x$name) == 1L && !is.na(x$name) && nzchar(x$name)
  }, NA))
  if (!ok) {
    cli::cli_abort(c("{.arg creators} must say who is making the deposit.",
                     "i" = "For example {.code creators = list(list(name = \"Smith, Jane\"))}."), call = NULL)
  }
}

# The files as they were read, under the names they have on the CER's site, and
# the manifest.
zenodo_files <- function(used) {
  path <- file.path(cer_cache_dir(), cer_cache_name(used$url))
  same <- vapply(seq_along(path), function(i) identical(cer_sha256(path[i]), used$sha256[i]), NA)
  if (!all(same)) {
    cli::cli_abort(c("{sum(!same)} file{?s} used in this session {?is/are} no longer in the cache, or {?has/have} changed since:",
                     stats::setNames(used$title[!same], rep("*", sum(!same))),
                     "i" = "Start a new session, get the data again and repeat the analysis."), call = NULL)
  }
  ending <- vapply(path, function(p) if (cer_kind(readBin(p, "raw", 512L)) == "xlsx") ".xlsx" else ".csv", "")
  name <- sub("[-.](csv|xlsx?|excel)$", "", basename(used$url))
  manifest <- tempfile("cer_manifest_", fileext = ".csv")
  cer_manifest_write(manifest)
  data.frame(path = c(path, manifest), name = c(make.unique(unname(paste0(name, ending)), "_"), "manifest.csv"))
}

zenodo_perform <- function(req, token, what) {
  req <- httr2::req_headers_redacted(req, Authorization = paste("Bearer", token))
  req <- httr2::req_timeout(req, 300)
  req <- httr2::req_error(req, is_error = function(resp) FALSE)
  resp <- tryCatch(httr2::req_perform(req), error = function(e) {
    cli::cli_abort(c("Could not reach Zenodo to {what}.", "x" = "{first_line(conditionMessage(e))}"), call = NULL)
  })
  status <- httr2::resp_status(resp)
  if (status >= 400L) {
    said <- tryCatch(httr2::resp_body_json(resp)$message, error = function(e) NULL)
    cli::cli_abort(c("Zenodo refused to {what} (HTTP {status}).",
                     "x" = if (is.character(said)) "{said}",
                     "i" = if (status %in% c(401L, 403L)) "Check the token: it must be able to write deposits."), call = NULL)
  }
  resp
}
