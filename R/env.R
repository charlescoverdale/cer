# What the package remembers during a session: the files used, the pages read,
# and the date set by cer_snapshot().
.cer_env <- new.env(parent = emptyenv())
.cer_env$manifest <- list()
.cer_env$pages <- list()
.cer_env$snapshot_date <- NULL

`%||%` <- function(x, y) if (is.null(x)) y else x
