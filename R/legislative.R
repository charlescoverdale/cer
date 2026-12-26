#' Address of a law on the Federal Register of Legislation
#'
#' Builds the address of a law from its number there. Methods of the ACCU
#' Scheme, the Safeguard Rule and the NGER determinations are all on the
#' Register. For a method, [cer_method_determination()] finds the number too.
#'
#' The number is not looked up, only checked for its form, and the Register
#' opens a page even for a number that does not exist. Follow the link and read
#' the title.
#'
#' @param instrument The number, such as `"F2024L01473"`. An instrument has an
#'   L, a compilation of one a C, and an Act is like `"C2011A00101"`.
#'
#' @return The address of its newest text.
#' @family reproducibility
#' @export
#' @examples
#' # Reforestation by Environmental or Mallee Plantings (FullCAM), 2024
#' cer_legislative_instrument("F2024L01473")
cer_legislative_instrument <- function(instrument) {
  ok <- is.character(instrument) && length(instrument) == 1L && !is.na(instrument)
  id <- if (ok) toupper(trimws(instrument))
  if (!ok || !grepl("^(F[0-9]{4}[LC][0-9]{5}|C[0-9]{4}[AC][0-9]{5})$", id)) {
    cli::cli_abort(c("{.arg instrument} must be a number from the Federal Register of Legislation.",
                     "i" = "For example {.val F2024L01473}."), call = NULL)
  }
  sprintf("https://www.legislation.gov.au/%s/latest/text", id)
}
