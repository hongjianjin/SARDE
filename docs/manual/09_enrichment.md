# 9. Step 5: Enrichment

Two analyses are available. Choose the comparison first.

## fGSEA (ranked-list enrichment)

- Uses **all tested genes**, ranked by the moderated t-statistic (default) or by sign(log2FC) x -log10(P-value). No significance cut-off is needed.
- **Gene set source:** an MSigDB collection (Hallmark, KEGG, Reactome, Gene Ontology, immunologic signatures; human and mouse) or your own GMT file ("custom"). Gene sets with fewer than 15 genes are skipped.
- Results can be shown as dot or bar plots for the top pathways per direction (5 to 25, default 10) and are saved as tables. By default only pathways with P < 0.05 are kept in the saved table.

## EnrichR (over-representation)

- The genes with the largest positive (up) and largest negative (down) ranking scores are submitted **separately** to EnrichR. Ranking: t-statistic (default) or sign(log2FC) x -log10(P-value). Number of genes per direction: 100, 250 (default) or 500.
- **No significance threshold is applied to this list.** If thousands of genes are significant, the top 250 are a subset of them. Check the number of significant genes in the summary (chapter 8) and, if you prefer a threshold-based list, submit your own list to EnrichR.
- Choose one or more EnrichR libraries. The query needs an internet connection, and libraries change over time, so note the date of your query. Terms with P < 0.05 (EnrichR P-value) are kept in the saved tables and plots; adjusted P-values are kept in the table.

## Other species

For species other than human and mouse, upload a GMT file with gene symbols that match the symbols in your count matrix.

## Reading the results

The result depends on how the gene list is defined, so treat a single enrichment table as a description, not a test of a hypothesis. Terms that pass the nominal P-value but not the adjusted P-value are suggestive only (chapter 14).
