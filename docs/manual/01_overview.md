# 1. What SARDE does

SARDE is an R Shiny application for bulk RNA-seq. You upload a raw count matrix and a sample table, check the data quality, run a pairwise differential expression analysis, look at the results, and run an enrichment analysis. No programming is needed.

**What it does**
- Differential expression with limma-voom for one pair of groups at a time, with an optional batch term.
- Quality control: library size, relative log expression (RLE) and PCA.
- If the count matrix contains ERCC spike-ins: ERCC quality control and a choice between standard (TMM) normalization and ERCC-based normalization.
- Enrichment: fGSEA (ranked list) and EnrichR (over-representation).
- A reproducibility folder with each differential expression run.

**What it does not do**
- Other differential expression engines (DESeq2, edgeR), time-series models, interaction designs, single-cell data.
- It needs raw counts, not FPKM or TPM.

**Should I use ERCC normalization?** Use it only if the same amount of ERCC spike-in RNA was added to every sample, the ERCC checks pass for all samples (chapter 6), and you expect or want to test for a global change in transcription. Otherwise start with standard normalization. When spike-ins are present, SARDE saves both results, so you can compare them; if they differ a lot, check the ERCC checks first (chapter 14).
