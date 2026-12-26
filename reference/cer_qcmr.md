# Data behind the Quarterly Carbon Market Report

The Regulator's quarterly report on Australia's carbon and renewable
energy markets comes with a workbook that holds the numbers behind its
figures. This reads one figure, or the list of figures.

## Usage

``` r
cer_qcmr(quarter = "latest", sheet = "Contents")
```

## Source

Clean Energy Regulator, Quarterly Carbon Market Reports,
<https://cer.gov.au/markets/reports-and-data/quarterly-carbon-market-reports>.
Licensed under CC BY 4.0.

## Arguments

- quarter:

  `"latest"` (the default), or a quarter such as `"2025q4"` or
  `"2025-Q4"`. Workbooks begin with the December quarter of 2023.
  Earlier reports are PDFs only, but the figures in a workbook go back
  many years.

- sheet:

  `"Contents"` (the default) for the list of figures, or a figure:
  `"Figure 1.1"` or `"1.1"`.

## Value

A
[cer_tbl](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md).
The list of figures has `figure`, `title` and `section`. A figure has
the columns of its sheet, usually `year` and `quarter` and then one for
each category, in lower case with underscores. The text printed under a
table is in the attribute `"notes"`.

Small numbers that the Regulator gives only as, say, "\<0.1" are
missing, and a warning says how many there are. Some figures are only a
picture, mostly those of prices, because the Regulator may not publish
the numbers. These stop with an error that says so.

## Details

Figure numbers change from one report to the next. Find a figure by its
title in the list, not by a number used before.

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try({
  figures <- cer_qcmr("2025q4")
  figures[grepl("holdings", figures$title), ]
  cer_qcmr("2025q4", "Figure 1.1")
})
options(op)
# }
```
