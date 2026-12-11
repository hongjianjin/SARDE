# Null-split false-positive check for TMM vs ERCC-based normalization.
#
# Within each biological group of the ERCC example (Example 3), samples are split
# into two pseudo-groups. No true difference exists, so every call is a false
# positive. Splits keep both batches in each arm so the batch-adjusted design is
# estimable. Run from the project root:  Rscript validation/null_split_fp.R
suppressPackageStartupMessages({ library(edgeR); library(limma); library(stringr); library(dplyr) })
source("module/RNAseq.Funcs.R")
source("module/RNAseq.ERCC.Func.R")

dat <- ReadMetaAndCountsERCC("data/Example3_sample_meta.txt",
                             "data/Example3_RSEM_with_ERCC_count.txt")
meta <- dat$meta; counts <- dat$counts; ercc <- dat$counts_ERCC
cat("Samples:", nrow(meta), " genes:", nrow(counts), " ERCC rows:", nrow(ercc), "\n")

# All splits of one group into arm A (size nA) and arm B with both batches in each arm
make_splits <- function(m, nA) {
  ids <- m$ID
  combos <- combn(ids, nA, simplify = FALSE)
  ok <- Filter(function(a) {
    b <- setdiff(ids, a)
    all(vapply(list(a, b), function(s) length(unique(m$BATCH[match(s, m$ID)])) == length(unique(m$BATCH)), TRUE))
  }, combos)
  # drop mirror duplicates when arms are equal size
  if (2 * nA == length(ids)) ok <- ok[!duplicated(lapply(ok, function(a) sort(c(paste(sort(a), collapse = "|"), paste(sort(setdiff(ids, a)), collapse = "|")))[1]))]
  ok
}

# TRUE when the two pseudo-groups are perfectly separated on PC1 of the TMM log-CPM
# values (top 5000 variable genes). Such a split follows the dominant hidden
# variation among the samples, so it is not a clean null.
pc1_separates <- function(a, b, ids) {
  d <- calcNormFactors(DGEList(counts[, ids]))
  lc <- cpm(d, log = TRUE); lc <- lc[rowSums(cpm(d) > 1) >= 2, , drop = FALSE]
  lc <- lc[order(apply(lc, 1, var), decreasing = TRUE)[seq_len(min(5000, nrow(lc)))], ]
  pc1 <- prcomp(t(lc))$x[, 1]
  max(pc1[a]) < min(pc1[b]) || max(pc1[b]) < min(pc1[a])
}

run_one <- function(a, b, m, use_ercc) {
  mm <- m[m$ID %in% c(a, b), ]
  mm$GROUP <- ifelse(mm$ID %in% a, "A", "B")
  out <- suppressWarnings(suppressMessages(capture.output(
    res <- RNAseqDE2(counts[, mm$ID], meta = mm, comp = "A_VS_B",
                     counts_ERCC = if (use_ercc) ercc[, mm$ID] else NULL))))
  de <- res$DE
  sh <- res$ErccShift; st <- res$ErccStat
  data.frame(pc1_aligned = pc1_separates(a, b, mm$ID), n_genes = nrow(de), fdr05 = sum(de$adj.P.Val < 0.05), fdr10 = sum(de$adj.P.Val < 0.10),
             p05 = mean(de$P.Value < 0.05),
             # ERCC QC for the pseudo-comparison (NA for TMM runs)
             shift_fc = if (use_ercc) sh$Shift_FC else NA, shift_auc = if (use_ercc) sh$AUC else NA,
             shift_call = if (use_ercc) sh$SHIFT else NA,
             nf_ratio_range = if (use_ercc) diff(range(st$nf_ERCC / st$nf_libSize)) else NA)
}

rows <- list()
for (g in unique(meta$GROUP)) {
  m <- meta[meta$GROUP == g, ]
  nA <- floor(nrow(m) / 2)
  sp <- make_splits(m, nA)
  cat(g, ": n =", nrow(m), ", splits =", length(sp), "\n")
  for (i in seq_along(sp)) {
    a <- sp[[i]]; b <- setdiff(m$ID, a)
    for (norm in c("TMM", "ERCC")) {
      r <- try(run_one(a, b, m, norm == "ERCC"), silent = TRUE)
      if (inherits(r, "try-error")) { cat("  failed:", g, i, norm, conditionMessage(attr(r, "condition")), "\n"); next }
      rows[[length(rows) + 1]] <- cbind(group = g, split = i, norm = norm, r)
    }
  }
}
res <- do.call(rbind, rows)
dir.create("validation/results", showWarnings = FALSE)
write.table(res, "validation/results/null_split_fp_by_split.txt", sep = "\t", quote = FALSE, row.names = FALSE)
summ <- aggregate(cbind(fdr05, fdr10, p05) ~ norm + pc1_aligned, res, function(x) round(mean(x), 4))
summ$n_splits <- as.vector(table(res$norm, res$pc1_aligned)[cbind(summ$norm, as.character(summ$pc1_aligned))])
summ$max_fdr05 <- aggregate(fdr05 ~ norm + pc1_aligned, res, max)$fdr05
write.table(summ, "validation/results/null_split_fp_summary.txt", sep = "\t", quote = FALSE, row.names = FALSE)
print(res); print(summ)
cat("\nExpected under a valid null: p05 ~ 0.05, fdr05 ~ 0.\n")
writeLines(capture.output(sessionInfo()), "validation/results/null_split_sessionInfo.txt")
