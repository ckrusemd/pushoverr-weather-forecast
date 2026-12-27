source("scripts/check-ci-library.R")
fails <- function(expr, pattern) {
  error <- tryCatch({ force(expr); NULL }, error = identity)
  stopifnot(inherits(error, "error"), grepl(pattern, conditionMessage(error)))
}
checked <- character()
ready <- function(package, quietly) {
  stopifnot(quietly)
  checked <<- c(checked, package)
  TRUE
}
stopifnot(check_ci_library("4.6.1", ready))
stopifnot(identical(checked, c("httr", "jsonlite", "suncalc", "ggplot2", "knitr", "rmarkdown")))
declaration <- readLines(".github/actions/setup-weather-packages/action.yml")
declared <- sub("^[[:space:]]+any::", "", grep("^[[:space:]]+any::", declaration, value = TRUE))
stopifnot(identical(checked, declared))
fails(check_ci_library("4.6.1", function(package, quietly) package != "suncalc"), "suncalc")
fails(check_ci_library("4.6.1", function(package, quietly) FALSE), "incomplete or incompatible")
fails(check_ci_library("4.5.2", function(...) stop("must not inspect the wrong runtime")), "R 4.6.1")
cat("CI library completeness, loadability and runtime guards passed\n")
