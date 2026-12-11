# Install the R packages SARDE needs. Run from the project root:
#   Rscript install.R
# Requires R >= 4.4. See README.md for the system libraries needed on Linux/macOS/Windows.

min_r <- "4.4.0"
if (getRversion() < min_r) {
  stop("SARDE requires R >= ", min_r, ". You are running R ", getRversion(), ".", call. = FALSE)
}

# CRAN packages
pkgs_cran <- c(
  # Shiny framework + UI
  "shiny", "shinydashboard", "shinydashboardPlus", "shinyalert", "shinyWidgets",
  "shinyjs", "shinydisconnect", "shinycssloaders", "bslib", "fresh",
  # Plotting
  "ggplot2", "ggrepel", "plotly", "heatmaply", "patchwork", "reshape2",
  "ggtext", "gridExtra", "scales", "scatterpie",
  # Tables / data manipulation / files
  "DT", "dplyr", "data.table", "tibble", "stringr", "tidyverse",
  "openxlsx", "zip", "markdown", "htmltools", "fontawesome",
  # Enrichment
  "enrichR", "msigdbr"
)

# Bioconductor packages
pkgs_bioc <- c("edgeR", "limma", "fgsea", "enrichplot", "rtracklayer")

if (!requireNamespace("BiocManager", quietly = TRUE)) {
  install.packages("BiocManager")
}

missing_cran <- pkgs_cran[!vapply(pkgs_cran, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_cran) > 0) {
  install.packages(missing_cran)
}

missing_bioc <- pkgs_bioc[!vapply(pkgs_bioc, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_bioc) > 0) {
  BiocManager::install(missing_bioc, ask = FALSE, update = FALSE)
}

still_missing <- c(pkgs_cran, pkgs_bioc)[!vapply(c(pkgs_cran, pkgs_bioc), requireNamespace, logical(1), quietly = TRUE)]
if (length(still_missing) > 0) {
  stop("These packages failed to install: ", paste(still_missing, collapse = ", "),
       ". Check the system libraries listed in README.md.", call. = FALSE)
}
message("All SARDE dependencies are installed. Launch the app with: shiny::runApp()")
