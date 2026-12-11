# Writes a reproducibility report for an ERCC and a non-ERCC analysis on the
# example data, then re-runs the generated script in a fresh R session and checks
# that it reports REPRODUCED. Run from the project root:  Rscript tests/smoke_report.R
suppressPackageStartupMessages({ library(edgeR); library(limma); library(stringr); library(dplyr) })
source("module/RNAseq.Funcs.R"); source("module/RNAseq.ERCC.Func.R"); source("module/RNAseq.Report.Func.R")
home <- normalizePath(".", winslash = "/")
rscript <- file.path(R.home("bin"), "Rscript")

rerun <- function(repDir) {
  out <- system2(rscript, c("-e", shQuote(sprintf(
    "setwd('%s'); Sys.setenv(SARDE_HOME='%s'); source('run_analysis.R')", gsub("\\\\", "/", repDir), home))),
    stdout = TRUE, stderr = TRUE)
  any(grepl("REPRODUCED", out)) && !any(grepl("DIFFERENT", out))
}

# ---- ERCC analysis (Example 3) ------------------------------------------------
d <- ReadMetaAndCountsERCC("data/Example3_sample_meta.txt", "data/Example3_RSEM_with_ERCC_count.txt")
out1 <- file.path(tempdir(), "ercc"); dir.create(out1)
f_ercc <- file.path(out1, "RNAseq_dKO_VS_WT_ERCC_log2CPM_diff.tsv")
f_tmm  <- file.path(out1, "RNAseq_dKO_VS_WT_TMM_log2CPM_diff.tsv")
invisible(capture.output({
  RNAseqDE2(d$counts, annotation = d$annotation, meta = d$meta, comp = "dKO_VS_WT", outFile = f_ercc, counts_ERCC = d$counts_ERCC)
  RNAseqDE2(d$counts, annotation = d$annotation, meta = d$meta, comp = "dKO_VS_WT", outFile = f_tmm)
}))
rep1 <- WriteReproducibilityReport(out1, "dKO_VS_WT", d$counts, d$meta, d$annotation, d$counts_ERCC,
  resultFiles = c("ERCC DE table" = f_ercc, "TMM DE table" = f_tmm),
  inputFiles = c("data/Example3_RSEM_with_ERCC_count.txt", "data/Example3_sample_meta.txt"), appDir = home)
stopifnot(!is.null(rep1), file.exists(file.path(rep1, "report.md")), file.exists(file.path(rep1, "sessionInfo.txt")))
stopifnot(rerun(rep1)); cat("ERCC report: re-run REPRODUCED\n")

# ---- standard analysis (Example 1) -------------------------------------------
raw <- ReadCount("data/Example1_RSEM_count2.txt", filterFlag = TRUE)
mt <- ReadMeta("data/Example1_meta2.txt")$used
grp <- unique(mt$GROUP); comp <- paste0(grp[2], "_VS_", grp[1])
out2 <- file.path(tempdir(), "std"); dir.create(out2)
f_std <- file.path(out2, paste0("RNAseq_", comp, "_log2CPM_diff.tsv"))
invisible(capture.output(RNAseqDE(raw$counts, annotation = raw$annotation, meta = mt, comp = comp, outFile = f_std)))
rep2 <- WriteReproducibilityReport(out2, comp, raw$counts, mt, raw$annotation, NULL,
  resultFiles = c("DE table" = f_std), inputFiles = c("data/Example1_RSEM_count2.txt", "data/Example1_meta2.txt"), appDir = home)
stopifnot(rerun(rep2)); cat("Standard report: re-run REPRODUCED\n")
cat("smoke_report: OK\n")
