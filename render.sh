#!/usr/bin/env bash
# Render the report to output/index.html and output/stats.pdf.
set -euo pipefail
cd "$(dirname "$0")"

Rscript -e 'rmarkdown::render("stats.Rmd", "all", output_dir = "output")'
mv output/stats.html output/index.html
