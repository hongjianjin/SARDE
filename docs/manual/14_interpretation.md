# 14. How to read the results

## Library size and RLE
A flat RLE plot, centred on zero, with boxes of similar size, means that samples are comparable after normalization. A sample far from the others is a reason to look at the data; do not remove a sample without a reason you can state.

## PCA
Groups should separate on one of the first components. If samples cluster by batch, or one group splits into two clusters on PC1, the comparison is confounded or the samples are heterogeneous. In our null comparisons on the example data, splitting a group along PC1 produced hundreds of "differentially expressed" genes with both normalizations (Supplementary Table Y), so a split that follows a principal component is not a null comparison.

## ERCC checks
PASS means that the spike-ins follow the expected dose-response and that replicates are consistent. It does not show that the experiment is sound. A flagged group shift means that the spike-in amount may differ between groups: do not use ERCC normalization. If the ERCC and TMM results differ a lot, find out why before you report either; report both if you can. In our null comparisons ERCC-based normalization did not reduce false positives (Supplementary Table Y), so choose it for its assumptions, not because it is expected to give fewer hits.

## Differential expression
A gene with a small FDR and a small fold change may be real but of little biological size; a large fold change with a large FDR is not supported. The summary shows four cut-off combinations; decide on one before you look at the lists. A larger number of genes is not better. With two or three replicates per group, results depend heavily on single samples; look at the expression of the top genes in each sample (boxplot, heatmap).

## Enrichment
The result of EnrichR depends on how the gene list is defined (top N or a threshold) and on the library version on the day of the query. fGSEA uses all genes and does not depend on a cut-off, so use it as a cross-check. Terms that pass only the nominal P-value are suggestive.

## When to distrust a result
- Fewer than three replicates per group, or one sample driving the result.
- Group and batch are confounded.
- The ERCC percentage differs between groups, or the ERCC correlation is below 0.9 for some samples, and ERCC normalization was used.
- Very low ERCC counts.
- A comparison that is split along a principal component.
- Large numbers of significant genes in a comparison where no difference is expected.
