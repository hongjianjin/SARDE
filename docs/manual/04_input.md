# 4. Step 1: Input

1. **Choose the data.** Press one of the example buttons (examples 1 and 2 have no ERCC spike-ins; example 3 has annotation and ERCC counts), or upload your count matrix and metadata file.
2. **Check the format settings.** Set the separator (tab, comma or semicolon) and the quote character if the preview does not look right. The Display option controls how much of the table is previewed.
3. **Select the species.** Choose human, mouse or other. The choice is checked against the gene identifiers; if the identifiers are neither human nor mouse, the selection falls back to "other". The species decides which gene sets are available for enrichment. For other species you must supply a GMT file (chapter 9).
4. **Filters.** "Exclude non-coding genes and pseudogenes" is on by default and needs a `bioType` column. Low-expression genes are removed automatically before the analysis (a gene is kept if its counts per million exceed about 0.1 CPM in at least as many samples as the smaller of the two compared groups).
5. **Press "Validate Input".** The app checks the files, the sample names and the species. If ERCC rows are found, you are told, and you must make an ERCC decision in the QC step before you can run the analysis.

Open the "Input Summary" box to see the number of genes and samples after validation.
