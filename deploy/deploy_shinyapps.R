# Deploy SARDE to shinyapps.io. Run from the project root after deploy/predeploy_check.sh passes:
#   Rscript deploy/deploy_shinyapps.R
# One-time account setup (not stored in this repository; get the token from the shinyapps.io dashboard):
#   rsconnect::setAccountInfo(name = "<account>", token = "<token>", secret = "<secret>")
# Only the files listed below are uploaded, so run folders under data/ (analysis outputs, logs) are never sent.
if (!requireNamespace("rsconnect", quietly = TRUE)) install.packages("rsconnect")
if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager")
options(repos = BiocManager::repositories())   # Bioconductor packages (edgeR, limma, fgsea)

app_files <- c(
  "app.R", "ui.R", "VERSION",
  list.files("module", pattern = "\\.R$", full.names = TRUE),
  list.files("www", recursive = TRUE, full.names = TRUE),
  list.files("docs", full.names = TRUE),
  list.files("data", pattern = "\\.txt$", full.names = TRUE)   # example data and ERCC reference only
)
app_files <- setdiff(unique(app_files), "module/RNAseq.ERCC.Main.R")   # standalone CLI script, not used by the app
app_files <- app_files[!grepl("Thumbs\\.db$", app_files)]
app_files <- app_files[!dir.exists(app_files)]   # drop directory entries such as docs/manual (the manual stays on GitHub)

account <- Sys.getenv("SHINYAPPS_ACCOUNT", unset = NA)
if (is.na(account)) stop("Set SHINYAPPS_ACCOUNT to your shinyapps.io account name.")
rsconnect::deployApp(appDir = ".", appFiles = app_files, appName = "sarde",
                     account = account, forceUpdate = TRUE)
