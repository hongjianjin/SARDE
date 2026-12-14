# 15. Troubleshooting

| Problem | Likely cause and what to do |
|---|---|
| Validation fails | Sample names in the metadata do not match the count matrix columns, a name has a character other than letters, digits, `-`, `_` or `.`, or the separator is wrong. Fix the file in QuickFile or change the separator in Step 1. |
| "Invalid expression matrix" | The file has no `gene`, `geneSymbol` or `symbol` column. |
| Species message | The identifiers do not look human or mouse. Choose "other"; for enrichment you need a GMT file. |
| ERCC not detected | ERCC rows must have symbols starting with `ERCC-`. ERCC normalization is also disabled if more than half of the samples have no ERCC reads. |
| The analysis button is disabled | The inputs have not been validated, or ERCC rows are present and you have not chosen a normalization. |
| No enrichment results | EnrichR needs internet access. For species other than human and mouse a GMT file is required. Terms are kept only at P < 0.05. |
| Upload fails | The file is larger than 100 MB. Remove columns you do not need. |
| The hosted app does not respond right after opening | After inactivity the server needs about 30 seconds to start. Wait for the page to finish loading, then click again. |
| The hosted app is is slow or disconnects during a large analysis | The hosted instance has limited memory. Use the local installation, or pick smaller gene-set collections. |
| Installation fails | `Rscript install.R` names the package that failed. Install the system libraries for your platform (chapter 2). |
| Results differ from another tool | Differences in filtering, normalization (TMM versus ERCC) or the statistical method are expected. Use `report.md` to see exactly what was done. |

If the problem is not listed, see the [FAQ](../SARDE_faq.md) or open an issue at https://github.com/hongjianjin/SARDE/issues, and attach `report.md` and `sessionInfo.txt` from the analysis folder.
