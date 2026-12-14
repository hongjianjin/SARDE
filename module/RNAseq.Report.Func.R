# =============================================================================
# Reproducibility report
#
# WriteReproducibilityReport() is called after each differential expression run.
# It writes a folder "reproducibility/" inside the analysis output folder, so it
# is included in the zip that users download. The folder contains:
#   inputs/        the exact objects passed to the DE function
#   run_analysis.R a script that re-runs the DE step and checks it against the
#                  result file written by the app
#   report.md      parameters, versions, file checksums, outputs
#   sessionInfo.txt
# =============================================================================

#' Package versions as a data frame
#'
#' @param pkgs Character vector of package names.
#' @return Data frame with package, version and source (CRAN/Bioconductor/other).
ReportPackageVersions <- function(pkgs) {
  out <- lapply(pkgs, function(p) {
    if (!requireNamespace(p, quietly = TRUE)) {
      return(data.frame(package = p, version = "not installed", source = NA_character_))
    }
    d <- utils::packageDescription(p)
    src <- if (!is.null(d$Repository)) d$Repository
           else if (!is.null(d$biocViews) || !is.null(d$git_url)) "Bioconductor"
           else "other"
    data.frame(package = p, version = as.character(d$Version), source = src)
  })
  do.call(rbind, out)
}

#' Write the reproducibility report for one analysis
#'
#' @param outDir Analysis output folder (a "reproducibility" subfolder is created).
#' @param comp Comparison string, for example "KD_VS_CTL".
#' @param counts Endogenous count matrix passed to the DE function.
#' @param meta Metadata table passed to the DE function.
#' @param annotation Annotation table or NULL.
#' @param counts_ERCC ERCC count matrix, or NULL for standard TMM normalization.
#' @param resultFiles Named character vector: label = path of each result file the
#'   DE step wrote (the first is used to verify the re-run).
#' @param inputFiles Character vector of the original uploaded files (for checksums).
#' @param settings Named list of extra settings to record (for example the gene
#'   filter flag, separator).
#' @param appDir Folder holding the SARDE source (to read the VERSION file).
#' @return Path of the report folder (invisibly), or NULL if writing failed.
WriteReproducibilityReport <- function(outDir, comp, counts, meta, annotation = NULL,
                                       counts_ERCC = NULL, resultFiles = character(0),
                                       inputFiles = character(0), settings = list(),
                                       appDir = getwd()) {
  tryCatch({
    repDir <- file.path(outDir, "reproducibility")
    inDir <- file.path(repDir, "inputs")
    dir.create(inDir, recursive = TRUE, showWarnings = FALSE)

    wt <- function(x, f) {
      write.table(x, file.path(inDir, f), sep = "\t", quote = FALSE, row.names = TRUE,
                  col.names = NA)
    }
    wt(counts, "counts_used.tsv")
    wt(meta, "meta_used.tsv")
    if (!is.null(annotation)) wt(annotation, "annotation_used.tsv")
    if (!is.null(counts_ERCC)) wt(counts_ERCC, "counts_ERCC_used.tsv")

    ercc <- !is.null(counts_ERCC)
    verFile <- file.path(appDir, "VERSION")
    sarde_version <- if (file.exists(verFile)) trimws(readLines(verFile, n = 1, warn = FALSE)) else "unknown"

    # ---- checksums -----------------------------------------------------------
    md5 <- function(f) if (length(f) && file.exists(f)) unname(tools::md5sum(f)) else NA_character_
    in_tab <- data.frame(file = basename(inputFiles), md5 = vapply(inputFiles, md5, ""),
                         stringsAsFactors = FALSE, row.names = NULL)
    used_files <- list.files(inDir, full.names = TRUE)
    used_tab <- data.frame(file = file.path("inputs", basename(used_files)),
                           md5 = vapply(used_files, md5, ""), stringsAsFactors = FALSE,
                           row.names = NULL)
    res_tab <- data.frame(label = names(resultFiles), file = basename(resultFiles),
                          md5 = vapply(resultFiles, md5, ""), stringsAsFactors = FALSE,
                          row.names = NULL)

    # ---- re-run script -------------------------------------------------------
    main_res <- if (length(resultFiles)) basename(resultFiles[[1]]) else NA_character_
    script <- c(
      "# Re-runs the differential expression step of this SARDE analysis.",
      sprintf("# Written by SARDE %s on %s.", sarde_version, format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
      "# Usage: set the working directory to this 'reproducibility' folder, set SARDE_HOME to the",
      "# SARDE folder (the one holding app.R), then source this file:",
      "#   setwd(\"path/to/analysis/reproducibility\"); Sys.setenv(SARDE_HOME = \"path/to/SARDE\")",
      "#   source(\"run_analysis.R\")",
      "suppressPackageStartupMessages({ library(edgeR); library(limma); library(stringr); library(dplyr) })",
      "here <- normalizePath(getwd())",
      "home <- Sys.getenv(\"SARDE_HOME\", unset = \"\")",
      "if (!nzchar(home)) stop(\"Set SARDE_HOME to the SARDE folder first.\")",
      "old <- setwd(home)",
      "source(\"module/RNAseq.Funcs.R\")",
      "source(\"module/RNAseq.ERCC.Func.R\")",
      "",
      "rd <- function(f) read.table(file.path(here, \"inputs\", f), sep = \"\\t\", header = TRUE,",
      "                             row.names = 1, check.names = FALSE, quote = \"\", comment.char = \"\")",
      "counts <- rd(\"counts_used.tsv\")",
      "meta   <- rd(\"meta_used.tsv\")",
      if (!is.null(annotation)) "annotation <- rd(\"annotation_used.tsv\")" else "annotation <- NULL",
      if (ercc) "counts_ERCC <- rd(\"counts_ERCC_used.tsv\")" else "counts_ERCC <- NULL",
      "meta$ID <- as.character(meta$ID)",
      "",
      sprintf("comp <- %s", deparse(comp)),
      "out <- tempfile(fileext = \".tsv\")",
      if (ercc) {
        "res <- RNAseqDE2(counts = counts, annotation = annotation, meta = meta, comp = comp,\n                 cutoff_count = 0, cutoff_cpm = 0, outFile = out, counts_ERCC = counts_ERCC)"
      } else {
        "res <- RNAseqDE(counts = counts, annotation = annotation, meta = meta, comp = comp,\n                cutoff_count = 0, outFile = out)"
      },
      "",
      "setwd(old)",
      "",
      "# Compare with the file written by the app",
      sprintf("ref_file <- file.path(here, \"..\", %s)", deparse(main_res)),
      "if (file.exists(ref_file)) {",
      "  a <- read.delim(out, check.names = FALSE); b <- read.delim(ref_file, check.names = FALSE)",
      "  key <- intersect(c(\"log2FC\", \"P.Value\", \"adj.P.Val\", \"FDR\"), intersect(names(a), names(b)))",
      "  same <- nrow(a) == nrow(b) && all(vapply(key, function(k) isTRUE(all.equal(a[[k]], b[[k]], tolerance = 1e-8)), TRUE))",
      "  cat(if (same) \"REPRODUCED: results match the app output.\\n\" else \"DIFFERENT: results do not match the app output.\\n\")",
      "} else cat(\"Reference file not found; re-run finished, results not compared.\\n\")"
    )
    writeLines(script, file.path(repDir, "run_analysis.R"))

    # ---- sessionInfo and versions -------------------------------------------
    si <- utils::capture.output(print(utils::sessionInfo()))
    writeLines(si, file.path(repDir, "sessionInfo.txt"))
    pkgs <- c("shiny", "edgeR", "limma", "fgsea", "msigdbr", "enrichR", "ggplot2", "plotly",
              "heatmaply", "dplyr", "data.table", "stringr")
    ver <- ReportPackageVersions(pkgs)

    md <- c(
      sprintf("# SARDE reproducibility report"),
      "",
      sprintf("- **SARDE version:** %s", sarde_version),
      sprintf("- **Created:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
      sprintf("- **R:** %s on %s", R.version.string, R.version$platform),
      sprintf("- **Comparison:** `%s`", comp),
      sprintf("- **Normalization:** %s", if (ercc) "ERCC spike-in normalization (a standard TMM run is also saved for comparison)" else "TMM (library-size) normalization"),
      "- **Differential expression:** limma-voom; significance by Benjamini-Hochberg adjusted P-values",
      "",
      "## Settings",
      "",
      "- Low-expression filter: automatic CPM cut-off from the median library size (`cutoff_count = 0`, `cutoff_cpm = 0`)",
      vapply(names(settings), function(n) sprintf("- %s: %s", n, paste(format(settings[[n]]), collapse = ", ")), ""),
      "",
      "## Inputs",
      "",
      "Original uploaded files (checksums let you confirm you have the same files):",
      "",
      "| file | md5 |", "|---|---|",
      if (nrow(in_tab)) sprintf("| %s | %s |", in_tab$file, in_tab$md5) else "| (none recorded) | |",
      "",
      "Objects passed to the DE function (after the app's preprocessing), saved in `inputs/`:",
      "",
      "| file | md5 |", "|---|---|",
      sprintf("| %s | %s |", used_tab$file, used_tab$md5),
      "",
      "## Outputs",
      "",
      "| result | file | md5 |", "|---|---|---|",
      if (nrow(res_tab)) sprintf("| %s | %s | %s |", res_tab$label, res_tab$file, res_tab$md5) else "| (none) | | |",
      "",
      "## How to re-run",
      "",
      "1. Install SARDE (see the README) and note the version above.",
      "2. In R: `setwd(\"<this folder>\"); Sys.setenv(SARDE_HOME = \"path/to/SARDE\"); source(\"run_analysis.R\")`.",
      "3. The script re-runs the DE step on the saved inputs and prints REPRODUCED when the result matches the app output.",
      "",
      "Plots and tables other than the DE result are produced from the DE result by the app's",
      "functions (`module/*.R`). Some of their settings (for example the volcano-plot cut-offs) are",
      "written to the session log file saved with the results; settings of the enrichment and fGSEA",
      "modules are not yet recorded in this report. Enrichment against EnrichR queries the online",
      "service at run time, and the EnrichR library versions are not recorded here; fGSEA uses",
      "the msigdbr version listed below.",
      "",
      "## Package versions",
      "",
      "| package | version | source |", "|---|---|---|",
      sprintf("| %s | %s | %s |", ver$package, ver$version, ifelse(is.na(ver$source), "", ver$source)),
      "",
      "Full `sessionInfo()` is in `sessionInfo.txt`."
    )
    writeLines(md, file.path(repDir, "report.md"))
    invisible(repDir)
  }, error = function(e) {
    message("[Report] Could not write reproducibility report: ", conditionMessage(e))
    NULL
  })
}

#' Record one enrichment run in the analysis folder
#'
#' Appends a row to `reproducibility/enrichment_settings.tsv` inside the analysis
#' folder (or, if the given folder has no `reproducibility` subfolder, the nearest
#' parent that has one), so that the ranking metric, gene-set libraries, list size,
#' species and the date of the EnrichR query are kept with the analysis.
#'
#' @param out_dir Analysis folder, or a folder inside it.
#' @param tool "EnrichR" or "fGSEA".
#' @param ... Named values to record (for example ranking, libraries, n_genes).
#' @return TRUE if a row was written, FALSE otherwise (invisibly). Never errors.
LogEnrichmentRun <- function(out_dir, tool, ...) {
  tryCatch({
    d <- normalizePath(out_dir, winslash = "/", mustWork = FALSE)
    repDir <- NULL
    for (i in 1:3) {
      if (dir.exists(file.path(d, "reproducibility"))) {
        repDir <- file.path(d, "reproducibility")
        break
      }
      d <- dirname(d)
    }
    if (is.null(repDir)) {
      return(invisible(FALSE))
    }
    vals <- list(...)
    vals <- lapply(vals, function(v) paste(as.character(v), collapse = ";"))
    ver <- tryCatch(trimws(readLines(file.path(getwd(), "VERSION"), n = 1, warn = FALSE)),
                    error = function(e) NA_character_)
    row <- data.frame(
      time = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
      tool = tool, sarde_version = ver, vals,
      stringsAsFactors = FALSE, check.names = FALSE
    )
    f <- file.path(repDir, "enrichment_settings.tsv")
    if (file.exists(f)) {
      old <- read.delim(f, stringsAsFactors = FALSE, check.names = FALSE, colClasses = "character")
      cols <- union(colnames(old), colnames(row))
      for (cc in setdiff(cols, colnames(old))) old[[cc]] <- NA_character_
      for (cc in setdiff(cols, colnames(row))) row[[cc]] <- NA_character_
      row <- rbind(old[, cols, drop = FALSE], row[, cols, drop = FALSE])
    }
    write.table(row, f, sep = "\t", quote = FALSE, row.names = FALSE)
    invisible(TRUE)
  }, error = function(e) {
    message("[Report] Could not record enrichment settings: ", conditionMessage(e))
    invisible(FALSE)
  })
}
