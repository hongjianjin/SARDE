# 8. Step 4: Visualize

At the top, **Choose panels and cutoffs** sets the thresholds used in this tab: log2FC (default 1), P-value (default 0.05) and FDR (default 0.05), and the number of top up- and down-regulated genes to label (default 10). Press **Apply cutoffs** to update the tables and plots. The count of differentially expressed genes under the current cut-offs is shown next to the button.

Panels (tick the ones you want):

- **Summary** and **DEGs table:** counts under the chosen cut-offs, and a table that can show the top N, the differentially expressed genes, or all genes.
- **PCA:** samples on the first two principal components, for the samples in the comparison.
- **Volcano plot:** differential expression results for all genes, with the top up- and down-regulated genes labelled. You can type gene symbols (comma separated) to highlight them and press Refresh. With ERCC analysis, the TMM and ERCC volcano plots are shown side by side.
- **AveExpr plot** and **MA plot:** expression levels against the difference between groups.
- **Boxplot:** expression of chosen genes by sample (default GAPDH and TOP1 for human, Gapdh and Top1 for mouse; type other symbols to change).
- **Heatmaps:** expression across samples, with a minimum cut-off setting, an optional box for genes to show, and a dendrogram option. With ERCC analysis there are two heatmaps (ERCC and TMM).

Plots are interactive; use the camera icon to save a picture. In ERCC mode the plots can be shown for ERCC and TMM results, which makes it easy to see where the two normalizations differ.
