# 2. Install and start

**Hosted application.** A hosted version is available at https://sarde.shinyapps.io/sarde (no installation needed). After a period of inactivity the first page load takes about 30 seconds while the server starts; wait for the page to finish loading before clicking. The hosted app has limited memory (1 GB), so for large gene-set collections (for example GO Biological Process) or large datasets use the local installation. Uploaded files and results are deleted when the session ends.

**Local installation.** SARDE is a Shiny app, not an R package. R 4.4 or newer is recommended.

1. Clone the repository: `git clone https://github.com/hongjianjin/SARDE.git`, then `cd SARDE`.
2. Install the system libraries that R packages need (Ubuntu or Debian: see the list in the README; macOS: `xcode-select --install`; Windows: install Rtools matching your R version).
3. Install the R packages from the project folder: `Rscript install.R`. The script installs CRAN and Bioconductor packages and reports any package that fails.
4. Start the app from the project folder: `shiny::runApp()`.

The first start takes several seconds while the packages load (about 8 seconds on a laptop in our test). The installation is checked automatically on Ubuntu, Windows and macOS with R 4.4 (R 4.6.2 also passed in December 2026). On Linux with R 4.6, if installing `fgsea` fails while compiling BiocParallel, see the Linux note in the README (install BH 1.90.0-1 first).

**Limits.** The upload limit is 100 MB per file. Results are written to a folder named after the date and time under `data/` in the project folder; the Download tab (chapter 10) packs them into a zip file.
