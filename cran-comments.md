# CRAN submission comments: cer 0.2.1

## Reason for this submission

Bug-fix release. In late November 2026 the Clean Energy Regulator moved
its Quarterly Carbon Market Report data workbooks off the reports page
onto one page per quarter, so `cer_qcmr()` in cer 0.2.0 fails for every
user and every quarter. This release follows the new page layout. It
comes a month after 0.2.0 because the function cannot be used at all
until it is fixed. Details in NEWS.md.

## R CMD check results

0 errors | 0 warnings | 2 notes (`R CMD check --as-cran --run-donttest`
with the remote incoming checks, R 4.5.2, macOS):

* Examples with elapsed time over 5 s: the `\donttest{}` examples for
  `cer_qcmr()` and `cer_sres_installations()` download from cer.gov.au.
  Their CPU time is under 1 s; the rest is the network.
* HTML Tidy on this machine is too old to validate the HTML manual.

Tests that need cer.gov.au are skipped on CRAN, and examples that reach
it are wrapped in `try()` inside `\donttest{}`.

## Downstream dependencies

None on CRAN.
