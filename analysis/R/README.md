# R visualization and descriptive statistics

Install R 4.4.3 (CI target), then install tidyverse and testthat using install.packages(c("tidyverse", "testthat")). Run from the repository root:

```bash
Rscript analysis/R/visualize.R analysis/demo/assembly.fasta analysis/demo/quality_report.tsv r-demo-results --synthetic
Rscript tests/test_visualize.R
```

The existing synthetic FASTA and CheckM2-format table are reused. Expected N50: 1000 bp; L50: 1; selected MAG rows: 2 of 5. The report includes four PNG figures, three TSV tables, Markdown and session information. For real data substitute the FASTA and CheckM2 paths and omit --synthetic. Use a new output directory. Thresholds can be configured through make_report() when sourcing the script in R; defaults match Python. No hypothesis tests are appropriate for these invented observations. Package versions are recorded at runtime, not locked. The report is regenerable but exact environment reproducibility requires a validated lockfile.
