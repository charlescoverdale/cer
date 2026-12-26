# Finding and downloading the Clean Energy Regulator's files.
#
# Three rules hold throughout:
#   - "there is no such file" (404) and "the CER did not answer" (a refusal, an
#     outage, no connection) are different things, and are reported as such.
#   - a download replaces the saved copy only once it is complete and is the
#     kind of file expected. The CER's site sends web pages and PDFs from the
#     same kind of address as its data.
#   - the CER overwrites most files at a fixed address, so a saved copy is used
#     for a day. After that it is fetched again. If that fails the old copy is
#     used, with a warning that gives its date.

CER_BASE_URL <- "https://cer.gov.au"
CER_REPORTS  <- "https://cer.gov.au/markets/reports-and-data"
CER_LICENCE  <- "CC BY 4.0"

# One request. `status` in the result is
#   "ok"      the response is in `resp`
#   "missing" the CER has nothing at this address
#   "failed"  refused, out of order or no connection. `reason` says which.
cer_perform <- function(url) {
  req <- httr2::request(url)
  req <- httr2::req_user_agent(req, "cer R package (https://github.com/charlescoverdale/cer)")
  req <- httr2::req_timeout(req, getOption("cer.timeout", 120))
  req <- httr2::req_throttle(req, capacity = 5, fill_time_s = 10, realm = "cer")
  req <- httr2::req_retry(
    req, max_tries = 3L, max_seconds = 30,
    # httr2 sleeps for as long as the server asks, whatever `max_seconds` says.
    # Report a long wait and let the user choose.
    is_transient = function(resp) {
      wait <- httr2::resp_retry_after(resp)
      httr2::resp_status(resp) %in% c(429L, 500L, 502L, 503L, 504L) &&
        (is.na(wait) || wait <= 20)
    }
  )
  req <- httr2::req_error(req, is_error = function(resp) FALSE)

  resp <- tryCatch(httr2::req_perform(req), error = function(e) e)
  if (inherits(resp, "error")) {
    cause <- conditionMessage(resp$parent %||% resp)
    return(list(status = "failed", reason = paste("The connection failed:", first_line(cause))))
  }
  code <- httr2::resp_status(resp)
  if (code %in% c(404L, 410L)) {
    return(list(status = "missing", reason = paste("There is nothing at", url)))
  }
  if (code >= 400L) {
    return(list(status = "failed", reason = sprintf("The CER's website answered with an error (HTTP %d).", code)))
  }
  if (!httr2::resp_has_body(resp)) {
    return(list(status = "failed", reason = "The CER's website sent an empty reply."))
  }
  list(status = "ok", resp = resp)
}

first_line <- function(x) strsplit(x, "\n", fixed = TRUE)[[1L]][1L]

# --- Files -------------------------------------------------------------------

# How many hours a saved copy is used for.
cer_cache_ttl <- function() {
  ttl <- getOption("cer.cache_ttl", default = 24)
  if (!is.numeric(ttl) || length(ttl) != 1L || is.na(ttl) || ttl < 0) {
    cli::cli_abort("Option {.code cer.cache_ttl} must be a single number of hours, zero or more.",
                   call = NULL)
  }
  ttl
}

cer_cache_name <- function(url) paste0("cer_", cli::hash_md5(url))

# The file at one address. Returns `path`, `url`, `retrieved` (when it was
# downloaded) and `sha256`, and records it in the session manifest.
cer_file <- function(url, title) {
  path <- file.path(cer_cache_dir(), cer_cache_name(url))
  have <- file.exists(path)
  age <- if (have) as.numeric(difftime(Sys.time(), file.mtime(path), units = "hours")) else Inf
  if (age >= cer_cache_ttl()) {
    cli::cli_inform(c("i" = "Downloading {title} from the CER."))
    got <- cer_download(url)
    if (got$status == "ok") {
      changed <- have && !identical(cer_sha256(path), cer_sha256(got$file))
      if (changed) {
        cli::cli_inform(c("i" = "The CER has changed this file since you downloaded it on {format(file.mtime(path), '%Y-%m-%d')}."))
      }
      if (!file.rename(got$file, path)) {
        file.copy(got$file, path, overwrite = TRUE)
        unlink(got$file)
      }
    } else if (have) {
      cli::cli_warn(c(
        "Could not download {title} again. Using the copy from {format(file.mtime(path), '%Y-%m-%d')}.",
        "x" = "{got$reason}"
      ))
    } else {
      cli::cli_abort(c("Could not download {title}.", "x" = "{got$reason}"),
                     class = c(paste0("cer_", got$status), "cer_download_error"), call = NULL)
    }
  }
  out <- list(path = path, url = url, title = title,
              retrieved = file.mtime(path), sha256 = cer_sha256(path))
  cer_manifest_add(out)
  out
}

# Download to a temporary file in the cache folder, and check that it is data.
cer_download <- function(url) {
  got <- cer_perform(url)
  if (got$status != "ok") return(got)
  body <- httr2::resp_body_raw(got$resp)
  kind <- cer_kind(body)
  if (kind %in% c("page", "pdf")) {
    return(list(status = "missing", reason = paste0(
      "The CER sent a ", if (kind == "pdf") "PDF" else "web page", ", not a data file, from ", url
    )))
  }
  file <- tempfile("cer_", tmpdir = cer_cache_dir(), fileext = ".part")
  writeBin(body, file)
  if (kind == "xlsx") {
    # A workbook is a zip archive with its index at the end, so one that was
    # cut short cannot be listed.
    whole <- tryCatch(nrow(utils::unzip(file, list = TRUE)) > 0L,
                      error = function(e) FALSE, warning = function(w) FALSE)
    if (!whole) {
      unlink(file)
      return(list(status = "failed", reason = "The download was cut short."))
    }
  }
  list(status = "ok", file = file)
}

# What a file is, from its first bytes: "xlsx", "pdf", "page" or "text".
cer_kind <- function(bytes) {
  start <- bytes[seq_len(min(length(bytes), 512L))]
  if (length(start) >= 2L && identical(start[1:2], charToRaw("PK"))) return("xlsx")
  txt <- rawToChar(start[start > as.raw(0) & start < as.raw(128)])
  if (startsWith(txt, "%PDF")) return("pdf")
  if (grepl("^[[:space:]]*<(!doctype|html|\\?xml|head)", txt, ignore.case = TRUE)) return("page")
  "text"
}

# --- Pages -------------------------------------------------------------------

# A page of the CER's site, kept for the session. The addresses of most yearly
# and quarterly files can only be found on the page that links them.
cer_page <- function(url) {
  held <- .cer_env$pages[[url]]
  if (!is.null(held) && difftime(Sys.time(), held$time, units = "hours") < 24) return(held)
  got <- cer_perform(url)
  if (got$status != "ok") return(got)
  out <- list(status = "ok", html = httr2::resp_body_string(got$resp), time = Sys.time())
  .cer_env$pages[[url]] <- out
  out
}

# The /document/ links on a page whose last part matches `pattern`.
cer_document_links <- function(html, pattern) {
  found <- regmatches(html, gregexpr("href=\"[^\"]*/document/[^\"?#]+", html))[[1L]]
  slug <- unique(sub("^.*/document/", "", found))
  slug <- grep(pattern, slug, value = TRUE, perl = TRUE)
  if (length(slug) == 0L) return(character(0))
  paste0(CER_BASE_URL, "/document/", slug)
}

# The first of `pages` that links a matching document. The CER has used
# several addresses for the same series over the years.
cer_find_document <- function(pages, pattern, what) {
  for (url in pages) {
    page <- cer_page(url)
    if (page$status == "failed") {
      cli::cli_abort(c("Could not look up {what}.", "x" = "{page$reason}"),
                     class = c("cer_failed", "cer_download_error"), call = NULL)
    }
    if (page$status == "missing") next
    links <- cer_document_links(page$html, pattern)
    if (length(links) > 0L) return(links)
  }
  character(0)
}
