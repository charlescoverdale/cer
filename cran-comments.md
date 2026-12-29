# CRAN submission comments: cer, next release after 0.2.1

## Reason for this submission

Several functions in 0.2.1 return wrong results without an error. For example,
`cer_sres_installations()` ignores its arguments, and `cer_accu_methods()` lists
closed methods as active. The package is cut from 33 functions to 9, and those that
stay are corrected. NEWS.md lists each fault, and what to use in place of each
removed function.

## R CMD check results

To be filled in from the final check before submission.

## Downstream dependencies

None: no reverse dependencies on 29 December 2026.

## Notes for CRAN reviewers

* Every example that downloads is wrapped in `try()` inside `\donttest{}`, and saves
  files in `tempdir()`.
* The tests need no internet. The live tests are skipped on CRAN.
