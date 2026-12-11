# Headless smoke test: load the app code and run an ERCC-aware DE comparison on
# the bundled example data. Exits with an error if anything fails.
# Run from the project root:  Rscript tests/smoke_pipeline.R
suppressPackageStartupMessages({ library(edgeR); library(limma); library(stringr); library(dplyr) })
source("module/RNAseq.Funcs.R")
source("module/RNAseq.ERCC.Func.R")

dat <- ReadMetaAndCountsERCC("data/Example3_sample_meta.txt",
                             "data/Example3_RSEM_with_ERCC_count.txt")
stopifnot(nrow(dat$meta) == 9, nrow(dat$counts_ERCC) > 80)

for (use_ercc in c(FALSE, TRUE)) {
  invisible(capture.output(
    res <- RNAseqDE2(dat$counts, meta = dat$meta, comp = "dKO_VS_WT",
                     counts_ERCC = if (use_ercc) dat$counts_ERCC else NULL)))
  de <- res$DE
  stopifnot(nrow(de) > 10000, all(c("log2FC", "P.Value", "adj.P.Val") %in% colnames(de)))
  cat(sprintf("%s normalization: %d genes tested, %d with FDR < 0.05\n",
              if (use_ercc) "ERCC" else "TMM", nrow(de), sum(de$adj.P.Val < 0.05)))
}
cat("smoke_pipeline: OK\n")
