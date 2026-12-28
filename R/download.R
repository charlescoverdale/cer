# Finding, downloading and saving the Clean Energy Regulator's files.
#
# Every request goes through cer_get(). Three rules hold:
#   - a download replaces the saved copy only once it is complete and is what was
#     asked for. The CER sends web pages and PDFs from the same kind of address
#     as its data.
#   - the CER overwrites most files at a fixed address, so a saved copy is used
#     for a day and then fetched again. If that fails the old copy is used, with a
#     warning that gives its date.
#   - web pages are saved like files. The addresses of the yearly files are only
#     given on them, so without them the saved files could not be found again when
#     the site is down.

CER_URL     <- "https://cer.gov.au"
CER_REPORTS <- "https://cer.gov.au/markets/reports-and-data"
CER_ISSUES  <- "https://github.com/charlescoverdale/cer/issues"

# --- One file or page --------------------------------------------------------

# Returns `path`, `url`, `title` and `retrieved` (when it was downloaded).
#   what    names it in a user's words, for messages
#   check   takes the path of a new download. Returns NULL if it is what was asked
#           for, or a sentence that says what is wrong
#   down    a sentence that says why an earlier request of the same call failed.
#           The site is then left alone and the saved copy used
#   say     whether to say that a download has started
# In the result, `down` says why the copy could not be brought up to date.
cer_get <- function(url, what, check, down = NULL, say = TRUE) {
  path <- file.path(cer_cache_dir(), paste0("cer_", cli::hash_md5(url)))
  ttl <- cer_cache_ttl()
  saved <- file.mtime(path)
  old <- is.na(saved) || difftime(Sys.time(), saved, units = "hours") >= ttl
  if (old && is.null(down)) {
    if (say) cli::cli_inform(c("i" = "Downloading {what} from the CER."))
    down <- cer_download(url, path, check)
  }
  if (!file.exists(path)) {
    cli::cli_abort(c(
      "Could not download {what}.",
      "x" = "{down}",
      "i" = "Address: {.url {url}}",
      "i" = "Try again later. If the address works in a browser and this error stays, please report it at {.url {CER_ISSUES}}."
    ), class = "cer_download_error", call = NULL)
  }
  list(path = path, url = url, title = what, retrieved = file.mtime(path), down = down)
}

# Say that a saved copy is being used because the CER's website did not answer.
cer_warn_saved <- function(file) {
  if (!is.null(file$down)) {
    cli::cli_warn(c(
      "Using the copy of {file$title} saved on {format(file$retrieved, '%Y-%m-%d')}, because a newer one could not be downloaded.",
      "x" = "{file$down}"
    ))
  }
  file
}

# A data file at a fixed address. For `header` see cer_check_data() and cer_read().
cer_file <- function(url, what, header = NULL) {
  cer_warn_saved(cer_get(url, what, cer_check_data(header)))
}

# Download to a temporary file beside `path`, look at it, and move it into place.
# Returns NULL, or a sentence that says what went wrong.
cer_download <- function(url, path, check) {
  got <- cer_request(url)
  if (is.character(got)) return(got)
  part <- tempfile("cer_", tmpdir = dirname(path), fileext = ".part")
  on.exit(unlink(part))
  writeBin(got, part)
  wrong <- check(part)
  if (!is.null(wrong)) return(wrong)
  if (!file.rename(part, path)) return(paste("It could not be saved in", dirname(path)))
  NULL
}

# Ask for one address, up to three times. Returns the reply as raw bytes, or a
# sentence that says why there is none.
cer_request <- function(url) {
  req <- httr2::request(url)
  req <- httr2::req_user_agent(req, "cer R package (https://github.com/charlescoverdale/cer)")
  req <- httr2::req_timeout(req, 120)
  req <- httr2::req_throttle(req, capacity = 5, fill_time_s = 10, realm = "cer")
  req <- httr2::req_retry(
    req, max_tries = 3L, max_seconds = 60, retry_on_failure = TRUE, backoff = function(i) 2 * i,
    # httr2 would sleep for as long as a server asks, so a long wait is not a retry.
    is_transient = function(resp) {
      httr2::resp_status(resp) %in% c(429L, 500L, 502L, 503L, 504L) &&
        !isTRUE(httr2::resp_retry_after(resp) > 20)
    }
  )
  req <- httr2::req_error(req, is_error = function(resp) FALSE)

  resp <- tryCatch(httr2::req_perform(req), error = function(e) e)
  if (inherits(resp, "error")) {
    cause <- conditionMessage(if (is.null(resp$parent)) resp else resp$parent)
    return(paste("The CER's website could not be reached:", strsplit(cause, "\n", fixed = TRUE)[[1L]][1L]))
  }
  code <- httr2::resp_status(resp)
  if (code %in% c(404L, 410L)) return("The CER has nothing at this address any more.")
  if (code >= 400L) return(sprintf("The CER's website answered with an error (HTTP %d).", code))
  if (!httr2::resp_has_body(resp)) return("The CER's website sent an empty reply.")
  httr2::resp_body_raw(resp)
}

# --- What a download should look like ----------------------------------------

# From its first bytes: "xlsx", "pdf", "page" or "text".
cer_kind <- function(path) {
  start <- readBin(path, "raw", 512L)
  if (length(start) >= 2L && identical(start[1:2], charToRaw("PK"))) return("xlsx")
  txt <- rawToChar(start[start > as.raw(0) & start < as.raw(128)])
  if (startsWith(txt, "%PDF")) return("pdf")
  if (grepl("^[[:space:]]*<(!doctype|html|\\?xml|head)", txt, ignore.case = TRUE)) return("page")
  "text"
}

# A workbook that is whole, or a text file with the right header. Without a
# `header`, only a workbook will do.
cer_check_data <- function(header) {
  function(path) switch(cer_kind(path),
    page = "The CER's website sent a web page instead of the file.",
    pdf = "The CER's website sent a PDF instead of a data file.",
    # A workbook is a zip archive with its index at the end, so one that was cut
    # short cannot be listed.
    xlsx = if (is.null(tryCatch(utils::unzip(path, list = TRUE), error = function(e) NULL, warning = function(w) NULL))) {
      "The download was cut short."
    },
    text = if (is.null(header)) {
      "The CER's website sent a text file instead of a workbook."
    } else if (is.null(cer_header_row(cer_rows(path, n = 20L), header))) {
      "The file no longer has the columns that this version of cer reads."
    }
  )
}

# A web page with at least one link that matches `pattern`.
cer_check_page <- function(pattern) {
  function(path) {
    if (cer_kind(path) != "page") return("The CER's website sent something other than a web page.")
    if (length(cer_links(path, pattern)) == 0L) "The page no longer links the data."
  }
}

# The addresses that a page links and that match `pattern`.
cer_links <- function(path, pattern) {
  html <- cer_text(path)
  found <- regmatches(html, gregexpr("href=\"[^\"#?]+", html))[[1L]]
  found <- grep(pattern, unique(sub("^href=\"", "", found)), value = TRUE)
  ifelse(startsWith(found, "/"), paste0(CER_URL, found), found)
}

# --- Yearly files --------------------------------------------------------------

# NGER and Safeguard data come as a file for each year. Each year has its own page,
# and the file is a link on it. The names of pages and files differ between years,
# so both are looked up. `%s` stands for "2024-25".
YEARLY <- list(
  corporate = list(
    first = 2009L, what = "NGER corporate data",
    index = paste0(CER_REPORTS, "/annual-nger-data-publication"),
    page = "/corporate-emissions-and-energy-data-%s/?$",
    # The page also has files on market-based emissions and on companies that
    # report for others. The 2015-16 file is called "...-2015-160-csv".
    file = "/document/greenhouse-and-energy-information-(registered-corporation-)?%s(0?-(csv|xlsx)|-0)?$",
    header = "^(Registered Corporation|Controlling corporation|Organisation name)"
  ),
  electricity = list(
    first = 2013L, what = "NGER electricity sector data",
    index = paste0(CER_REPORTS, "/annual-nger-data-publication"),
    page = "/electricity-sector-emissions-and-generation-data-%s/?$",
    file = "/document/greenhouse-and-energy-information-designated-generation-facilit(y|ies)-%s(-0)?$",
    header = "^Facility name$"
  ),
  safeguard = list(
    first = 2017L, what = "Safeguard facility data",
    index = paste0(CER_REPORTS, "/safeguard-data"),
    page = "/(%s-baselines-and-emissions-data|safeguard-facility-(covered|reported)-emissions(-data)?-%s)/?$",
    file = "/document/(safeguard-facilit(y|ies)-data-%s|(%s-)?baselines-and-emissions-table(-%s)?)(-0|-excel|-csv)?$",
    header = "^Facility name$"
  )
)

# The file for one year, or for the newest year if `year` is NULL. The result has
# `year` as well.
yearly_file <- function(series, year = NULL) {
  s <- YEARLY[[series]]
  if (!is.null(year)) year <- cer_year(year, s$first)

  any_year <- gsub("%s", "20[0-9]{2}-[0-9]{2}", s$page, fixed = TRUE)
  index <- cer_get(s$index, s$what, cer_check_page(any_year), say = FALSE)
  link <- cer_links(index$path, any_year)
  link_year <- as.integer(sub("^.*(20[0-9]{2})-[0-9]{2}.*$", "\\1", basename(link))) + 1L
  have <- sort(unique(link_year))
  # A year's page can go up before its file, so look at the newest two.
  wanted <- if (is.null(year)) utils::head(rev(have), 2L) else intersect(year, have)
  if (length(wanted) == 0L) {
    cli::cli_abort(c("The CER has no {s$what} for {cer_fy(year)}.",
                     "i" = "It has {cer_fy(have[1L])} to {cer_fy(have[length(have)])}."),
                   class = "cer_download_error", call = NULL)
  }

  down <- index$down
  for (y in wanted) {
    title <- paste(s$what, "for", cer_fy(y))
    is_page <- function(path) if (cer_kind(path) != "page") "The CER's website sent something other than a web page."
    page <- cer_get(link[link_year == y][1L], title, is_page, down = down, say = FALSE)
    down <- page$down
    files <- cer_links(page$path, gsub("%s", cer_fy(y), s$file, fixed = TRUE))
    if (length(files) > 0L) {
      if (y != wanted[1L]) {
        cli::cli_inform(c("i" = "The CER has a page for {cer_fy(wanted[1L])} but no data on it yet. This is {cer_fy(y)}."))
      }
      return(c(yearly_download(files, title, s$header, down), year = y))
    }
  }
  cli::cli_abort(c("Could not find {title} on the CER's page for that year.",
                   "i" = "Look at {.url {page$url}}. If the data are there, please report it at {.url {CER_ISSUES}}."),
                 class = "cer_download_error", call = NULL)
}

# Each year has up to two versions of a file and their names do not say which is
# the workbook, so look inside. Workbooks are preferred: the text versions are saved
# by hand from them, and some have cells run together (electricity, 2013-14).
yearly_download <- function(urls, title, header, down) {
  first <- NULL
  for (url in urls) {
    file <- cer_get(url, title, cer_check_data(header), down = down, say = is.null(first))
    down <- file$down
    if (cer_kind(file$path) == "xlsx") return(cer_warn_saved(file))
    if (is.null(first)) first <- file
  }
  cer_warn_saved(first)
}

# --- Saved files -------------------------------------------------------------

# How many hours a saved copy is used for.
cer_cache_ttl <- function() {
  ttl <- getOption("cer.cache_ttl", default = 24)
  if (!is.numeric(ttl) || length(ttl) != 1L || is.na(ttl) || ttl < 0) {
    cli::cli_abort("The option {.code cer.cache_ttl} must be a number of hours, zero or more.", call = NULL)
  }
  ttl
}

cer_cache_dir <- function(create = TRUE) {
  dir <- getOption("cer.cache_dir", default = tools::R_user_dir("cer", "cache"))
  if (!is.character(dir) || length(dir) != 1L || is.na(dir) || !nzchar(dir)) {
    cli::cli_abort("The option {.code cer.cache_dir} must be the path of one folder.", call = NULL)
  }
  if (create && !dir.exists(dir) && !dir.create(dir, recursive = TRUE, showWarnings = FALSE)) {
    cli::cli_abort("Could not create the folder {.path {dir}} for downloaded files.", call = NULL)
  }
  dir
}

#' Delete the files this package has downloaded
#'
#' Downloaded files are saved and used again for a day. Delete them to get the
#' newest data now, or to free the space.
#'
#' Files are saved in `tools::R_user_dir("cer", "cache")`. Two options change that:
#' * `options(cer.cache_ttl = 1)` uses saved files for one hour instead of 24;
#' * `options(cer.cache_dir = "data/cer")` saves them in a folder of your own. Only
#'   files that this package wrote are ever deleted from it.
#'
#' @return `NULL`, invisibly. A message says how many files were deleted.
#' @export
#' @examples
#' op <- options(cer.cache_dir = file.path(tempdir(), "cer"))
#' cer_clear_cache()
#' options(op)
cer_clear_cache <- function() {
  dir <- cer_cache_dir(create = FALSE)
  files <- list.files(dir, full.names = TRUE)
  files <- files[!dir.exists(files)]
  # The standard folder is the package's own. A folder that the user chose may hold
  # their work, so there only the names that this package gives count: "cer_" and an
  # MD5 digest, a download that was interrupted, and the names used up to 0.2.1.
  if (!is.null(getOption("cer.cache_dir"))) {
    mine <- "^cer_[0-9a-f]{32}$|^cer_[0-9a-f]+\\.part$|^[0-9]{10}_[0-9]{4}(\\.[A-Za-z0-9]+)?(\\.sha256)?$"
    files <- files[grepl(mine, basename(files))]
  }
  unlink(files)
  gone <- sum(!file.exists(files))
  cli::cli_inform("Deleted {gone} downloaded file{?s} from {.path {dir}}.")
  if (gone < length(files)) cli::cli_warn("Could not delete {length(files) - gone} file{?s}.")
  invisible(NULL)
}
