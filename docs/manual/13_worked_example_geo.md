# 13. Worked example B: a published data set with ERCC spike-ins (GSE132705)

This chapter analyzes a public human data set, KAP1/TRIM28 knockout versus control in HCT116 cells (Bacon et al., Mol Cell 2020; GEO series GSE132705), with SARDE 3.0.1. It shows how to turn a count file from GEO into the two files SARDE needs. The numbers below come from running SARDE's functions on the prepared files on 12-14 December 2026. [Screenshots of the application for this chapter are to be added; the views are listed in step 6.]

## 1. Get the count file

1. On the GEO page for GSE132705, download `GSE132705_featurecounts_KO1_RNASeq.txt.gz` (about 0.5 MB) from the supplementary files. The second file in the series (KO2) has no spike-ins and is not used here. Unpack the file.
2. The file is a featureCounts table. It has a comment line that starts with `#`, then a header with the columns `Geneid`, `Chr`, `Start`, `End`, `Strand` and `Length`, followed by one column per sample whose name is the full path of the alignment file (for example `.../Ctrl_1Aligned.sortedByCoord.out.bam`). The rows are the genes and 92 `ERCC-xxxxx` spike-ins.

## 2. Prepare the count matrix

SARDE needs a gene symbol column and one column per sample. In a spreadsheet or in R:

- delete the comment line;
- keep `Geneid` and the six sample columns, and delete `Chr`, `Start`, `End`, `Strand` and `Length`;
- rename `Geneid` to `gene` and the sample columns to the short names `Ctrl_1`, `Ctrl_2`, `Ctrl_3`, `KO_1`, `KO_2` and `KO_3`;
- save as a tab-delimited text file.

The result has 19,894 rows (genes and the 92 ERCC rows) and 7 columns. The ERCC rows keep their names (`ERCC-00002` and so on), which is how SARDE finds them.

## 3. Prepare the metadata

Make a tab-delimited file with the columns `ID`, `NEWNAME` and `GROUP`, one row per sample (the QuickFile metadata editor can create it from the matrix, chapter 11):

| ID | NEWNAME | GROUP |
|---|---|---|
| Ctrl_1 | Ctrl_1 | Ctrl |
| Ctrl_2 | Ctrl_2 | Ctrl |
| Ctrl_3 | Ctrl_3 | Ctrl |
| KO_1 | KO_1 | KO |
| KO_2 | KO_2 | KO |
| KO_3 | KO_3 | KO |

## 4. Load and validate (Step 1)

Upload the two files, select **human**, and press **Validate Input**. The count file has no annotation columns, so the option to exclude non-coding genes has no effect, and all genes that pass the expression filter are tested. SARDE reports 6 samples and the detection of 92 spike-in transcripts.

## 5. Quality control and the normalization choice (Step 2)

The QC tab shows ERCC checks that all pass:

- ERCC percentage 1.05 to 1.25% in all six samples (inside the usual 0.5 to 5%);
- correlation with the expected spike-in concentrations 0.963 to 0.975 in every sample (threshold 0.9);
- CV of the ERCC percentage 6.6% (KO) and 5.2% (Ctrl), both below 15%;
- ERCC normalization factors between 0.90 and 1.10.

The ERCC percentage is similar in the two groups (fold shift 0.96, P = 0.49), so the group shift test is not flagged. In this data set the spike-ins behave as expected, so the checks do not argue against ERCC normalization; which one to use then depends on whether you expect a global change in transcription (chapter 1). Here we choose **Proceed with ERCC normalization** to follow the example, and compare it with the standard normalization in step 6.

## 6. Run the comparison (Steps 3 and 4)

In Step 3 set Group1 to **KO** and Group2 to **Ctrl** and press **Perform differential analysis**. The views to look at in Step 4 (and to capture for this chapter) are the ERCC QC summary with the shift test, the summary table, the volcano plots for the two normalizations, and the gene boxplots for TRIM28 and ACTL8.

With ERCC normalization, 13,586 genes are tested and 5,729 have an FDR below 0.05 (2,555 up and 3,174 down); 1,211 genes also have |log2FC| of at least 1. With standard TMM normalization, 9,045 genes have an FDR below 0.05 (4,493 up and 4,552 down). TRIM28 is down-regulated in the knockout and ACTL8 is up-regulated, as in the published analysis. A comparison of the log2 fold changes with the earlier analysis in our supplement shows a correlation above 0.999 over the shared genes. The ERCC counts above (5,729 genes; 2,555 up and 3,174 down) are the ones shown in panel B of revised Figure S1 in the manuscript supplement, and panels D and E of that figure show the EnrichR Hallmark results for the up-regulated and down-regulated genes.

## 7. Enrichment (Step 5)

For the ranked-list analysis (fGSEA) choose the Hallmark collection and the t-statistic ranking. With the default settings (seed 42), 18 Hallmark gene sets have P < 0.05 and 13 have an FDR below 0.05; the highest-ranked up-regulated sets are MYC targets V2 (NES 1.88), oxidative phosphorylation (1.82), p53 pathway (1.81) and interferon alpha response (1.72).

For EnrichR with the default of 250 genes per direction, 5,729 genes are significant, so the 250 per direction are a small, top-ranked part of them (the largest FDR among the submitted genes is 1.6e-20). With the KEGG 2026 library queried on 12 December 2026, no term had an adjusted P-value below 0.05; the Hallmark library gave 4 terms for the up-regulated and 12 for the down-regulated genes. EnrichR libraries change over time, so note the date of your query. Results from fGSEA and EnrichR use different gene lists and need not agree.

## 8. What to report

Say which normalization you used and why, give the number of replicates (three per group, so results depend strongly on single samples), the cut-offs, the enrichment method with its settings and query date, and keep the analysis folder with its `reproducibility` subfolder (chapter 10).
