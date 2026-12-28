# Note in inst/extdata/sources.csv where a bundled table came from and when it was
# built. Used by the other scripts in this folder.
stamp <- function(name, url, title) {
  path <- "inst/extdata/sources.csv"
  old <- utils::read.csv(path, colClasses = "character")[c("file", "title", "url", "built")]
  new <- rbind(old[old$file != name, ], data.frame(file = name, title = title, url = url, built = format(Sys.Date())))
  utils::write.csv(new[order(new$file), ], path, row.names = FALSE)
}
