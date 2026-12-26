# Reading the CER's files.
#
# Everything is read as text and converted by rules, because R's own guesses
# go wrong here: postcodes lose their leading zero, "N/A" in one cell turns a
# column of numbers into text, and dates are day first.

# Read a data file. Returns a data frame of text with the CER's own column
# names. `header` is a pattern that the header row must contain: workbooks
# have a title and notes above it, and their number differs between files.
cer_read <- function(file, header, sheet = 1L) {
  kind <- cer_kind(readBin(file$path, "raw", 512L))
  raw <- if (kind == "xlsx") {
    as.data.frame(suppressMessages(readxl::read_excel(
      file$path, sheet = sheet, col_names = FALSE, col_types = "text",
      .name_repair = "minimal"
    )))
  } else {
    utils::read.csv(text = cer_read_text(file$path), header = FALSE,
                    colClasses = "character", check.names = FALSE,
                    na.strings = character(0), blank.lines.skip = TRUE)
  }
  cer_table(raw, header, file$title)
}

# Split a sheet into its header and its rows.
cer_table <- function(raw, header, what) {
  is_header <- function(i) {
    cells <- trimws(as.character(unlist(raw[i, ], use.names = FALSE)))
    cells <- cells[!is.na(cells) & nzchar(cells)]
    length(cells) >= 2L && any(grepl(header, cells, ignore.case = TRUE))
  }
  row <- Find(is_header, seq_len(min(nrow(raw), 20L)))
  if (is.null(row)) {
    cli::cli_abort(c(
      "The layout of {what} has changed, and this version of cer cannot read it.",
      "i" = "Please report it at {.url https://github.com/charlescoverdale/cer/issues}."
    ), class = "cer_layout_error", call = NULL)
  }
  names <- as.character(unlist(raw[row, ], use.names = FALSE))
  out <- raw[-seq_len(row), !is.na(names) & nzchar(trimws(names)), drop = FALSE]
  names(out) <- cer_clean_names(names[!is.na(names) & nzchar(trimws(names))])
  out[] <- lapply(out, cer_missing)
  out <- out[rowSums(!is.na(out)) > 0L, , drop = FALSE]
  rownames(out) <- NULL
  out
}

# Most of the CER's text files are UTF-8, and some are Windows-1252. Read as
# UTF-8, those stop at the first unusual letter and the rest is lost.
cer_read_text <- function(path) {
  bytes <- readBin(path, what = "raw", n = file.size(path))
  txt <- rawToChar(bytes[bytes != as.raw(0)])
  if (!validUTF8(txt)) txt <- iconv(txt, from = "CP1252", to = "UTF-8", sub = "byte")
  Encoding(txt) <- "UTF-8"
  sub("^\ufeff", "", txt)
}

cer_clean_names <- function(x) {
  x <- gsub("[^a-z0-9]+", "_", tolower(x))
  gsub("^_+|_+$", "", x)
}

# The CER writes "missing" in several ways, sometimes with a stray quote mark.
cer_missing <- function(x) {
  x <- trimws(as.character(x))
  x[tolower(gsub("^'", "", x)) %in% c("", "-", "n/a", "na", "nil", "not applicable")] <- NA
  x
}

# Text to numbers. Stops if a cell is neither a number nor missing: a figure
# that cannot be read should not turn into a gap.
cer_number <- function(x, column) {
  plain <- gsub("[, ]", "", x)
  bad <- !is.na(plain) & !grepl("^[-+]?([0-9]+\\.?[0-9]*|\\.[0-9]+)([eE][-+]?[0-9]+)?$", plain)
  if (any(bad)) {
    cli::cli_abort(c(
      "Column {.field {column}} has a value that is not a number: {.val {x[bad][1L]}}.",
      "i" = "Please report it at {.url https://github.com/charlescoverdale/cer/issues}."
    ), class = "cer_layout_error", call = NULL)
  }
  as.numeric(plain)
}

# Dates are day/month/year, or the year first. An Excel cell gives the number
# of days since 30 December 1899.
cer_date <- function(x) {
  out <- as.Date(rep(NA_character_, length(x)))
  dmy <- !is.na(x) & grepl("^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4}$", x)
  ymd <- !is.na(x) & grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}", x)
  num <- !is.na(x) & grepl("^[0-9]{5}(\\.[0-9]+)?$", x)
  out[dmy] <- as.Date(x[dmy], format = "%d/%m/%Y")
  out[ymd] <- as.Date(substr(x[ymd], 1L, 10L))
  out[num] <- as.Date(floor(as.numeric(x[num])), origin = "1899-12-30")
  out
}

# "Mar-23" to 1 March 2023. Month names are matched in English whatever the
# computer's language.
cer_month <- function(x) {
  part <- regmatches(x, regexec("^([A-Za-z]{3})[a-z]*[- ]([0-9]{2}|[0-9]{4})$", x))
  as.Date(vapply(part, function(p) {
    m <- if (length(p) == 3L) match(tolower(p[2L]), tolower(month.abb)) else NA
    if (is.na(m)) return(NA_character_)
    y <- as.integer(p[3L])
    sprintf("%04d-%02d-01", if (y < 100L) 2000L + y else y, m)
  }, ""))
}

# Postcodes are text of four digits. Excel stores some as numbers.
cer_postcode <- function(x) {
  x <- sub("\\.0+$", "", trimws(as.character(x)))
  short <- !is.na(x) & grepl("^[0-9]{1,3}$", x)
  x[short] <- sprintf("%04d", as.integer(x[short]))
  x
}

# A column the package needs. The CER renames columns between years, so this
# says plainly when one has gone, instead of carrying on without it.
cer_need <- function(df, column, what) {
  if (!column %in% names(df)) {
    cli::cli_abort(c(
      "{what} no longer has a {.field {column}} column, so this version of cer cannot read it properly.",
      "i" = "Please report it at {.url https://github.com/charlescoverdale/cer/issues}."
    ), class = "cer_layout_error", call = NULL)
  }
  df[[column]]
}

# --- Arguments ---------------------------------------------------------------

CER_STATES <- c(
  NSW = "New South Wales", VIC = "Victoria", QLD = "Queensland",
  SA = "South Australia", WA = "Western Australia", TAS = "Tasmania",
  NT = "Northern Territory", ACT = "Australian Capital Territory"
)

# State codes from codes or full names, in either case.
cer_state_code <- function(state) {
  if (is.null(state)) return(NULL)
  x <- toupper(trimws(as.character(state)))
  full <- match(x, toupper(CER_STATES))
  x[!is.na(full)] <- names(CER_STATES)[full[!is.na(full)]]
  bad <- !x %in% names(CER_STATES)
  if (length(x) == 0L || any(bad)) {
    cli::cli_abort(c(
      "{.arg state} must be one or more of {.val {names(CER_STATES)}}, or NULL for all.",
      "x" = if (any(bad)) "Not a state: {.val {as.character(state)[bad]}}."
    ), call = NULL)
  }
  unique(x)
}

# Rows whose text contains any of `patterns`, ignoring case. The patterns are
# plain text, so "(sequestration" is safe.
cer_contains <- function(x, patterns, arg) {
  if (is.null(patterns)) return(rep(TRUE, length(x)))
  if (!is.character(patterns) || length(patterns) == 0L || anyNA(patterns) || any(!nzchar(patterns))) {
    cli::cli_abort("{.arg {arg}} must be text to look for, or NULL for everything.", call = NULL)
  }
  hit <- lapply(tolower(patterns), function(p) grepl(p, tolower(x), fixed = TRUE))
  Reduce(`|`, hit) & !is.na(x)
}

# A single financial year, given as the calendar year it ends in or as
# "2024-25". Returns the year it ends in.
cer_year <- function(year, first, arg = "year") {
  ok <- length(year) == 1L && !is.na(year)
  if (ok && is.character(year) && grepl("^[0-9]{4}[-/][0-9]{2}([0-9]{2})?$", year)) {
    from <- as.integer(substr(year, 1L, 4L))
    ok <- (from + 1L) %% 100L == as.integer(substr(year, nchar(year) - 1L, nchar(year)))
    year <- from + 1L
  }
  y <- if (ok) suppressWarnings(as.numeric(year)) else NA
  if (is.na(y) || y != round(y) || y < first || y > 2100) {
    cli::cli_abort(c(
      "{.arg {arg}} must be a financial year from {first}, as the year it ends in or as text.",
      "i" = "For July 2024 to June 2025, use {.val {2025}} or {.val 2024-25}."
    ), call = NULL)
  }
  as.integer(y)
}

cer_fy <- function(end) sprintf("%d-%02d", end - 1L, end %% 100L)

cer_as_date <- function(x, arg) {
  if (is.null(x)) return(NULL)
  d <- tryCatch(as.Date(x), error = function(e) NA)
  if (length(d) != 1L || is.na(d)) {
    cli::cli_abort("{.arg {arg}} must be a single date such as {.val 2020-06-30}.", call = NULL)
  }
  d
}
