# 10. Step 6: Download and the reproducibility folder

## Download

The Download tab lists the analysis folders created in this session. Tick the folders you want, press **Refresh** if the list is not current, and press **Download** to receive one zip file. If no folder is listed, the zip file contains the files currently in the project folder.

## The reproducibility folder

Every differential expression run writes a `reproducibility` folder inside its analysis folder:

- `report.md`: SARDE version, date, R version and platform, comparison, normalization, settings, MD5 checksums of the uploaded files, of the tables used and of the result files, instructions to re-run, and the versions of the main packages.
- `inputs/`: the count, metadata, annotation and (if used) ERCC tables exactly as passed to the analysis.
- `run_analysis.R`: re-runs the differential expression step.
- `sessionInfo.txt`: the output of `sessionInfo()`.
- `enrichment_settings.tsv`: one row for each enrichment run you start in Step 5 (EnrichR or fGSEA), with the date and time, SARDE version, comparison, ranking metric or ranking file, gene-set libraries, number of genes per direction (EnrichR), species and the date of the query. The EnrichR query date matters because the libraries are updated over time.

**To re-run:** set the R working directory to the `reproducibility` folder, set the environment variable `SARDE_HOME` to the SARDE folder (the one that contains `app.R`), and run `source("run_analysis.R")`. The script reloads the saved tables, repeats the analysis and prints `REPRODUCED` if the result file is identical to the one written by the app, or `DIFFERENT` if it is not.

**What it does not cover.** The `report.md` and the re-run script cover the differential expression step only; enrichment results are not re-computed by `run_analysis.R`. Plot settings (cut-offs, labels) are not recorded; note them yourself if you need them.
