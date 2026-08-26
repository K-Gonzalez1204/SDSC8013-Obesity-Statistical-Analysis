# Check (and optionally install) the R packages used by the analysis.
#
# Checking is safe when this file is sourced. Installation is available only
# when this file is run directly with `Rscript requirements.R --install`.

minimum_versions <- c(
  tidyverse = "2.0.0",
  tidymodels = "1.4.1",
  broom = "1.0.12",
  brant = "0.3.0"
)

check_dependencies <- function(install = FALSE) {
  missing <- character()
  outdated <- character()
  outdated_names <- character()

  for (package in names(minimum_versions)) {
    required <- package_version(minimum_versions[[package]])
    if (!requireNamespace(package, quietly = TRUE)) {
      missing <- c(missing, package)
      next
    }
    installed <- packageVersion(package)
    if (installed < required) {
      outdated <- c(outdated, sprintf("%s (%s; need >= %s)", package, installed, required))
      outdated_names <- c(outdated_names, package)
    }
  }

  if (length(missing) == 0L && length(outdated) == 0L) {
    cat("All required packages meet their minimum versions.\n")
    return(invisible(TRUE))
  }

  if (length(missing) > 0L) {
    cat("Missing packages:", paste(missing, collapse = ", "), "\n")
  }
  if (length(outdated) > 0L) {
    cat("Outdated packages:", paste(outdated, collapse = "; "), "\n")
  }

  if (!install) {
    cat("Run `Rscript requirements.R --install` to install or update them.\n")
    return(invisible(FALSE))
  }

  install.packages(unique(c(missing, outdated_names)))
  check_dependencies(install = FALSE)
}

# MASS and nnet are recommended R packages and are loaded by the analysis.
if (sys.nframe() == 0L) {
  install_requested <- "--install" %in% commandArgs(trailingOnly = TRUE)
  check_dependencies(install = install_requested)
}
