# Compare a total with the Regulator's headline total

Checks a number of yours against
[`cer_qcmr_reference()`](https://charlescoverdale.github.io/cer/reference/cer_qcmr_reference.md)
and warns if they are far apart.

## Usage

``` r
cer_reconcile(value, quarter, measure, sum_column = NULL, warn_pct = 0.02)
```

## Arguments

- value:

  One number, or a data frame with a column to add up.

- quarter:

  One quarter, such as `"2024-Q4"`.

- measure:

  One of the series in
  [`cer_qcmr_reference()`](https://charlescoverdale.github.io/cer/reference/cer_qcmr_reference.md).

- sum_column:

  The column to add up, if `value` is a data frame with more than one
  column of numbers.

- warn_pct:

  Warn if the difference is a larger share of the headline total than
  this. The default, 0.02, is 2 per cent.

## Value

A data frame with one row: `measure`, `quarter`, `value`, `reference`
(the headline total), `diff` (`value` less `reference`), `pct_diff`
(`diff` as a share of `reference`, so 0.01 is 1 per cent, or missing if
`reference` is zero), `unit` and `source`.

## Details

Small differences are normal. The Regulator corrects its registers after
a report has come out, and a register downloaded today includes what has
happened since the quarter ended.

## See also

Other reconciliation:
[`cer_qcmr_reference()`](https://charlescoverdale.github.io/cer/reference/cer_qcmr_reference.md)

## Examples

``` r
cer_reconcile(158.4e6, "2024-Q4", "accu_cumulative_issuances")

# \donttest{
op <- options(cer.cache_dir = tempdir())
try({
  # Everything issued up to today, so more than at the end of the quarter
  projects <- cer_accu_projects()
  cer_reconcile(projects, "2026-Q3", "accu_cumulative_issuances",
                sum_column = "accus_total_units_issued", warn_pct = 0.1)
})
options(op)
# }
```
