#!/usr/bin/env bash
# Run before every deployment to shinyapps.io. From the project root:  bash deploy/predeploy_check.sh
# Fails (non-zero exit) if any check fails.
set -eu
echo "1/3 pipeline smoke test";  Rscript tests/smoke_pipeline.R
echo "2/3 reproducibility report smoke test";  Rscript tests/smoke_report.R
echo "3/3 app starts and serves its page";  bash tests/smoke_app.sh
echo "predeploy_check: OK"
