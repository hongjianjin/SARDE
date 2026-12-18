# 12. Worked example A: mouse data with ERCC spike-ins (Example 3)

This chapter follows the bundled **Example 3** from start to finish: nine mouse samples (WT, n = 5; dKO, n = 4) with 92 ERCC spike-in transcripts. Screenshots were taken with SARDE 3.0.1 on 13 December 2026. The numbers below are those shown on the screens and will be the same when you repeat the steps.

## 1. Load and validate (Step 1)

Press **Try example 3 [with annotation & ERCC counts]**. The species is set to mouse. Press **Validate Input**.

![Step 1 with example 3 loaded](img/12_01_input_example3.jpg)

The Input Summary reports a 21,900 x 9 count matrix, a 9 x 4 metadata table, the mouse species and "ERCC counts detected: 92 spike-in transcripts".

![Input summary after validation](img/12_02_validated.jpg)

## 2. Quality control (Step 2)

Because spike-ins were found, the QC tab asks you to choose a normalization. Before choosing, look at the four QC tabs.

**PCA plots.** The two groups separate on PC1 with both normalizations (TMM: PC1 30.6%; ERCC: PC1 46.2%). With ERCC normalization the groups are more clearly separated.

![PCA with TMM and with ERCC normalization](img/12_03_ercc_qc_pca.jpg)

**ERCC QC 1.** All nine samples PASS: the correlation between observed and expected spike-in levels is 0.96 to 0.995 in every sample (the threshold is 0.9). The ERCC percentage is 1.1 to 1.8%, inside the usual range of 0.5 to 5%. The ERCC normalization factors differ from the library-size factors (for example sample SRR7850871: 1.33 against 1.00).

![ERCC QC table 1](img/12_04_ercc_qc_table1.jpg)

**ERCC QC 2.** The CV of the ERCC percentage is 11.2% in WT and 8.4% in dKO. Both are below 15% and PASS.

![ERCC QC table 2](img/12_05_ercc_qc_table2.jpg)

## 3. Choose the normalization

All checks pass, so ERCC normalization is allowed by the quality checks. Press **Proceed with ERCC normalization**. (The shift test in step 5 must still be looked at.)

## 4. Run the comparison (Step 3)

Set Group1 to **dKO** and Group2 to **WT**, so that the results describe dKO relative to WT, and press **Perform differential analysis**. The analysis takes about half a minute.

![Choosing the comparison](img/12_06_analyze_choose.jpg)

## 5. Look at the results (Step 4)

**Summary.** With ERCC normalization, 8,878 genes have an FDR below 0.05 (8,727 up and 151 down). With the stricter combination of |log2FC| > 1 and FDR < 0.05 there are 760 genes (720 up and 40 down). The same example analyzed with TMM gives 3,977 genes at FDR < 0.05, so the two normalizations give very different answers.

![Summary table](img/12_07_visualize_summary.jpg)

**ERCC QC summary and shift test.** The box at the top of the tab repeats the QC for the two groups compared. The shift test does not flag a shift (SHIFT = FALSE): the fold shift of the ERCC percentage (dKO relative to WT) is 0.73, which is above the 0.667 limit, although the AUC is 0 (every dKO sample has a lower ERCC percentage than every WT sample; P = 0.003 by t-test).

![Library sizes and shift test](img/12_08_ercc_shift_test.jpg)

**Volcano plots.** The TMM volcano plot is roughly symmetric around zero. The ERCC volcano plot is not: almost all of the genes are shifted towards positive log2 fold changes. The same comparison, rebuilt with SARDE 3.1.0, is shown in revised Figure S2 of the manuscript supplement (ERCC and TMM volcano plots in panels B and C, fGSEA of the Gene Ontology Biological Process collection in panels D and E); the counts quoted here (8,727 up and 151 down with ERCC; 2,203 up and 1,774 down with TMM) are the ones printed in that figure.

![Volcano plots with TMM and ERCC normalization](img/12_09_volcano_tmm_vs_ercc.jpg)

## 6. How to read this example

- The quality checks pass, and the shift test is below its threshold, so SARDE does not stop you from using ERCC normalization.
- Even so, the dKO samples have consistently lower ERCC percentages (about 27% lower), and the ERCC volcano plot shows a global upward shift: 8,727 up against 151 down. This is the pattern expected if dKO cells have more total RNA per cell (a global increase in expression) and the same amount of spike-in was added. It is also the pattern that would result if the spike-in amount differed between the groups. The data alone cannot tell these apart.
- Therefore the result should be reported with the assumption stated (the same amount of spike-in added per equal number of cells in every sample) and with the TMM result next to it. Decide how to describe it on the basis of what you know about how the samples were prepared, not on the number of significant genes.
- Genes that are significant under both normalizations are the safer set to follow up. Chapter 14 describes the checks in more detail.

Download the results as described in chapter 10. The analysis folder contains both result tables and the `reproducibility` folder.
