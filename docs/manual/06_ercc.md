# 6. ERCC spike-ins

If the count matrix has ERCC rows (symbols starting with `ERCC-`), SARDE shows the ERCC QC tab and asks you to choose a normalization before the analysis can start. ERCC normalization is switched off if more than half of the samples have no ERCC reads.

## What ERCC normalization does

Normalization factors are calculated with the TMM method on the ERCC counts (using each sample's endogenous library size) and used in place of the factors calculated from the genes. The ERCC counts themselves are not tested. For the assumptions and the criteria, see Supplementary Note X of the paper.

## The QC tab

- **PCA and library size** for TMM and for ERCC normalization, side by side.
- **ERCC spike-in level by group:** the ERCC percentage (ERCC reads as a percentage of endogenous reads). In control samples 0.5 to 5% is typical, and 1 to 2% is ideal. This is guidance and is not flagged automatically.
- **ERCC QC 1 (level, correlation and normalization factor):** for each sample, the correlation between the observed log2 counts and the known log2 concentrations of the spike-ins. **PASS if the correlation is above 0.9** (above 0.95 is ideal), otherwise WARN. The ERCC normalization factor is shown for each sample.
- **ERCC QC 2 (consistency across replicates):** the coefficient of variation (CV) of the ERCC percentage within each group. **PASS if the CV is below 15%**, otherwise WARN.
- **Group shift test** (per comparison): after the analysis (chapter 7) the Visualize tab opens with an "ERCC QC Summary" box (tabs Library Stats, QC1 and QC2) that includes a "Shift Test" table with the fold shift, AUC and P-value for the two compared groups, and the "ERCC Normalisation Factors (DE comparison)". A shift is flagged (SHIFT) when the AUC is at least 0.9 and the fold shift is at least 1.5 (or the reverse). A flagged shift means the spike-in amount may differ between groups, and ERCC results for that comparison should not be used. Always look at this table before you report an ERCC-normalized result.

## Making the decision

Press **Proceed with ERCC normalization** or **Use TMM normalization**. The choice enables the analysis button. If any sample is WARN, or a shift is flagged, start with TMM. When spike-ins are used, a standard TMM run is saved as well, so you can compare the two sets of results.
