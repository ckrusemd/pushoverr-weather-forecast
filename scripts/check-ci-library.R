#!/usr/bin/env Rscript
# Loading namespaces also checks compiled dependency compatibility after restore.
check_ci_library <- function(version = getRversion(), available = requireNamespace) {
  if (!identical(as.character(version), "4.6.1")) stop("Weather CI requires R 4.6.1")
  packages <- c("httr", "jsonlite", "suncalc", "ggplot2", "knitr", "rmarkdown")
  missing <- packages[!vapply(packages, available, logical(1), quietly = TRUE)]
  if (length(missing)) stop("Weather R library is incomplete or incompatible: ", paste(missing, collapse = ", "))
  cat("Verified weather R library:", paste(packages, collapse = ", "), "\n")
  invisible(TRUE)
}
if (sys.nframe() == 0L) check_ci_library()
