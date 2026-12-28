# The guide and the README need the Clean Energy Regulator's website, which
# R CMD check must not depend on. So they are run here, by hand, and the results
# are committed. After changing the .orig file or README.Rmd, or for new data,
# install the package and run from its root:
#
#   Rscript vignettes/precompute.R
#
# Then read the results: text about the numbers may need changing too.

withr::with_dir("vignettes", knitr::knit("safeguard-reform.Rmd.orig", output = "safeguard-reform.Rmd",
                                         quiet = TRUE, envir = new.env(parent = globalenv())))
rmarkdown::render("README.Rmd", quiet = TRUE, envir = new.env(parent = globalenv()))
