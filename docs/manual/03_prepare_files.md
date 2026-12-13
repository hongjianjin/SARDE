# 3. Prepare your files

SARDE needs two tab- or comma-delimited text files, each with a header line.

## Count matrix

- **Raw counts** (for example from RSEM, HTSeq or featureCounts). FPKM and TPM are not accepted.
- One row per gene. A column named `gene`, `geneSymbol` or `symbol` holds the gene symbol (capitalization is ignored). Gene symbols are required; they are used for species validation and enrichment.
- Optional annotation columns, such as `geneID`, `bioType` and `annotationLevel`. A `bioType` column lets SARDE exclude non-coding genes. If annotation columns are missing, the app still runs.
- One column per sample. The column names must match the `ID` column of the metadata.
- **ERCC spike-ins** are rows whose symbol starts with `ERCC-` (for example `ERCC-00002`). They are detected automatically.

## Metadata

| Column | Required | Meaning |
|---|---|---|
| `ID` | yes | Sample name as written in the count matrix |
| `NEWNAME` | yes | The name used in plots and tables |
| `GROUP` | yes | Group label (for example `WT`, `KO`) |
| `BATCH` | no | Batch label; added to the model as an additive term if it has more than one level, and used for plot shapes |
| `GENDER` | no | Added to the model in the same way |

Names may contain letters, digits, `-`, `_` and `.`; other characters are rejected at validation.

## Making the metadata file

Use QuickFile (chapter 11): "Create metadata from matrix" builds the table from the column names of your count matrix, and you can then edit the `NEWNAME`, `GROUP` and `BATCH` columns. You can also write it in a spreadsheet and save it as tab-delimited text.

## Data from GEO or other sources

Count files from public repositories often have extra comment lines, annotation columns (chromosome, start, end, strand, length) or path-like sample names. Remove the comment lines, keep one gene symbol column and the sample columns, and rename the samples before upload. The worked example in chapter 13 shows this for a featureCounts file.
