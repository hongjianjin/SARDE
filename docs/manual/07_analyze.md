# 7. Step 3: Analyze

1. **Choose the comparison.** Group1 is the experimental group and Group2 the control; log2 fold changes are Group1 relative to Group2.
2. **Press "Perform differential analysis".** The button is enabled after validation and, if ERCC rows are present, after the normalization choice.
3. **What is done.** Genes are filtered, normalization factors are calculated (TMM or ERCC), counts are transformed with voom, and a linear model is fitted with limma (with a batch term if a `BATCH` column has more than one level). The app checks that each group has matched replicates.
4. **Where the results go.** A folder named `<comparison>_<date and time>` is created in the project folder. It contains the differential expression table (log2 fold change, average expression, t-statistic, P-value and Benjamini-Hochberg FDR), normalized expression tables, ranked gene lists, QC outputs and the `reproducibility` folder (chapter 10).
5. **Summary.** The Summary panel in the Visualize tab (chapter 8) counts up- and down-regulated genes for four combinations: P < 0.05; FDR < 0.05; |log2FC| > 1 and P < 0.05; and |log2FC| > 1 and FDR < 0.05.

You can analyze more than one comparison in the same session; each one gets its own folder.
