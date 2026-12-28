# Reading the CER's files, and the arguments that functions share.
#
# Everything is read as text and converted by rules, because R's own guesses go
# wrong here: postcodes lose their leading zero, "N/A" in one cell turns a column of
# numbers into text, and dates are day first.

# Stop because a file is not laid out as this version of the package expects.
cer_changed <- function(what, detail) {
  cli::cli_abort(c("Could not read {what}, which has changed.", "x" = "{detail}",
                   "i" = "Please report it at {.url {CER_ISSUES}}."),
                 class = "cer_layout_error", call = NULL)
}

# --- Files -------------------------------------------------------------------

# A data file as a data frame of text, with the CER's own column names in lower case.
# `header` is a pattern that one cell of the header row must match: there can be a
# title and notes above it, and their number differs between files.
cer_read <- function(file, header, sheet = 1L) {
  raw <- tryCatch(cer_rows(file$path, sheet), error = function(e) {
    cli::cli_abort(c("Could not read the saved copy of {file$title}.",
                     "x" = "{strsplit(conditionMessage(e), '\n')[[1L]][1L]}",
                     "i" = "Delete it with {.run cer::cer_clear_cache()} and try again."),
                   class = "cer_layout_error", call = NULL)
  })
  cer_table(raw, header, file$title)
}

# The cells of a workbook's sheet or of a text file, as text.
cer_rows <- function(path, sheet = 1L, n = -1L) {
  if (cer_kind(path) == "xlsx") {
    return(as.data.frame(suppressMessages(readxl::read_excel(
      path, sheet = sheet, col_names = FALSE, col_types = "text", .name_repair = "minimal"
    ))))
  }
  utils::read.csv(text = cer_text(path), header = FALSE, colClasses = "character", check.names = FALSE,
                  na.strings = character(0), blank.lines.skip = TRUE, nrows = n)
}

# Most of the CER's text files are UTF-8, and some are Windows-1252. Read as UTF-8,
# those stop at the first unusual letter and the rest is lost.
cer_text <- function(path) {
  bytes <- readBin(path, what = "raw", n = file.size(path))
  txt <- rawToChar(bytes[bytes != as.raw(0)])
  if (!validUTF8(txt)) txt <- iconv(txt, from = "CP1252", to = "UTF-8", sub = "byte")
  Encoding(txt) <- "UTF-8"
  sub("^\ufeff", "", txt)
}

# The number of the header row, or NULL.
cer_header_row <- function(raw, header) {
  Find(function(i) {
    cells <- trimws(as.character(unlist(raw[i, ], use.names = FALSE)))
    cells <- cells[!is.na(cells) & nzchar(cells)]
    length(cells) >= 2L && any(grepl(header, cells, ignore.case = TRUE))
  }, seq_len(min(nrow(raw), 20L)))
}

# Split a sheet into its header and its rows.
cer_table <- function(raw, header, what) {
  row <- cer_header_row(raw, header)
  if (is.null(row)) cer_changed(what, "The row with the column names could not be found.")
  title <- trimws(as.character(unlist(raw[row, ], use.names = FALSE)))
  named <- !is.na(title) & nzchar(title)
  out <- raw[-seq_len(row), named, drop = FALSE]
  names(out) <- gsub("^_+|_+$", "", gsub("[^a-z0-9]+", "_", tolower(title[named])))
  out[] <- lapply(out, cer_missing)
  out <- out[rowSums(!is.na(out)) > 0L, , drop = FALSE]
  if (nrow(out) == 0L) cer_changed(what, "It has column names but no rows.")
  rownames(out) <- NULL
  out
}

# A column the package needs. The CER renames columns between years.
cer_need <- function(df, column, what) {
  if (!column %in% names(df)) cer_changed(what, paste0("It has no column called \"", column, "\"."))
  df[[column]]
}

# Rename columns to one set of names. `spec` is a named vector: the name to use, and
# a pattern for the names the CER has given it. A column that matches nothing is
# reported and kept, so that a new one is noticed.
cer_standard <- function(df, spec, what, required) {
  used <- character(0)
  out <- list()
  for (name in names(spec)) {
    hit <- setdiff(grep(spec[[name]], names(df), value = TRUE), used)
    if (length(hit) > 1L) {
      cer_changed(what, paste0("More than one column could be \"", name, "\": ", toString(hit), "."))
    }
    if (length(hit) == 0L && name %in% required) cer_need(df, name, what)
    out[[name]] <- if (length(hit) == 1L) df[[hit]] else rep(NA_character_, nrow(df))
    used <- c(used, hit)
  }
  extra <- setdiff(names(df), used)
  extra <- extra[!vapply(df[extra], function(x) all(is.na(x)), NA)]
  if (length(extra) > 0L) {
    cli::cli_warn("{what}: {length(extra)} new column{?s}, kept at the end as text: {.field {extra}}.")
  }
  cbind(as.data.frame(out), df[extra])
}

# --- Cells -------------------------------------------------------------------

# The CER writes "missing" in several ways, sometimes with a stray quote mark.
cer_missing <- function(x) {
  x <- trimws(as.character(x))
  x[tolower(gsub("^'", "", x)) %in% c("", "-", "n/a", "na", "nil", "not applicable")] <- NA
  x
}

# Text to numbers, and to dates. A cell that is neither missing nor readable is an
# error: it should not turn into a gap.
cer_number <- function(x, column) {
  plain <- gsub("[, ]", "", x)
  cer_unreadable(x, !is.na(plain) & !grepl("^[-+]?([0-9]+\\.?[0-9]*|\\.[0-9]+)([eE][-+]?[0-9]+)?$", plain), column, "a number")
  as.numeric(plain)
}

# Dates are day/month/year, or the year first. An Excel cell gives the number of days
# since 30 December 1899.
cer_date <- function(x, column) {
  out <- as.Date(rep(NA_character_, length(x)))
  dmy <- grepl("^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4}$", x)
  ymd <- grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}", x)
  day <- grepl("^[0-9]{5}(\\.[0-9]+)?$", x)
  out[dmy] <- as.Date(x[dmy], format = "%d/%m/%Y")
  out[ymd] <- as.Date(substr(x[ymd], 1L, 10L), format = "%Y-%m-%d")
  out[day] <- as.Date(floor(as.numeric(x[day])), origin = "1899-12-30")
  cer_unreadable(x, !is.na(x) & is.na(out), column, "a date")
  out
}

cer_unreadable <- function(x, bad, column, kind) {
  if (any(bad)) cer_changed(paste0("column \"", column, "\""), paste0("\"", x[bad][1L], "\" is not ", kind, "."))
}

# Postcodes are text of four digits. Excel stores some as numbers.
cer_postcode <- function(x) {
  x <- sub("\\.0+$", "", trimws(as.character(x)))
  short <- grepl("^[0-9]{1,3}$", x)
  x[short] <- sprintf("%04d", as.integer(x[short]))
  x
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

# One of `choices`, or the first if the argument was left alone.
cer_choice <- function(x, choices, arg) {
  if (identical(x, choices)) return(choices[1L])
  i <- if (is.character(x) && length(x) == 1L) pmatch(x, choices) else NA
  if (is.na(i)) cli::cli_abort("{.arg {arg}} must be one of {.val {choices}}, not {.val {x}}.", call = NULL)
  choices[i]
}

# Text to look for, or NULL.
cer_patterns <- function(x, arg) {
  if (!is.null(x) && (!is.character(x) || length(x) == 0L || anyNA(x) || any(!nzchar(trimws(x))))) {
    cli::cli_abort("{.arg {arg}} must be text to look for, or NULL for everything.", call = NULL)
  }
  x
}

# Which of `x` contain any of `patterns`, ignoring case. The patterns are plain text,
# so "(sequestration" is safe.
cer_contains <- function(x, patterns) {
  if (length(patterns) == 0L) return(rep(TRUE, length(x)))
  hit <- lapply(tolower(patterns), function(p) grepl(p, tolower(x), fixed = TRUE))
  Reduce(`|`, hit) & !is.na(x)
}

# A single financial year, given as the calendar year it ends in or as "2024-25".
# Returns the year it ends in.
cer_year <- function(year, first) {
  y <- NA_real_
  if (length(year) == 1L && is.numeric(year)) y <- as.numeric(year)
  if (length(year) == 1L && is.character(year)) {
    x <- gsub("[/\u2013]", "-", trimws(year))
    if (grepl("^[0-9]{4}$", x)) y <- as.numeric(x)
    if (grepl("^[0-9]{4}-([0-9]{2}|[0-9]{4})$", x)) {
      end <- as.numeric(substr(x, 1L, 4L)) + 1
      if (end %% 100 == as.numeric(substr(x, nchar(x) - 1L, nchar(x)))) y <- end
    }
  }
  if (is.na(y) || y != round(y) || y < first || y > 2100) {
    cli::cli_abort(c(
      "{.arg year} must be one financial year from {cer_fy(first)}, as the year it ends in or as text.",
      "i" = "For July 2024 to June 2025, use {.val {2025}} or {.val 2024-25}."
    ), call = NULL)
  }
  as.integer(y)
}

cer_fy <- function(end) sprintf("%d-%02d", as.integer(end) - 1L, as.integer(end) %% 100L)
