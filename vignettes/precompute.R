# The guides and the README need the Clean Energy Regulator's website, which
# R CMD check must not depend on. So they are run here, by hand, and the results
# are committed. After changing a .orig file or README.Rmd, or for new data, run
# from the package root:
#
#   Rscript vignettes/precompute.R
#
# Then read the results: text about the numbers may need changing too.

pkgload::load_all(".", quiet = TRUE, helpers = FALSE)

for (orig in list.files("vignettes", pattern = "[.]Rmd[.]orig$", full.names = TRUE)) {
  message("Rendering ", orig)
  cer_manifest_clear()
  withr::with_dir("vignettes", {
    knitr::knit(basename(orig), output = sub("[.]orig$", "", basename(orig)),
                quiet = TRUE, envir = new.env(parent = globalenv()))
  })
}
cer_manifest_clear()
knitr::knit("README.Rmd", "README.md", quiet = TRUE, envir = new.env(parent = globalenv()))
