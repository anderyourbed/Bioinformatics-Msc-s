# Synthetic demonstration

From a fresh clone of portfolio-v2, with Python 3.11 and R 4.4.3 installed:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r analysis/requirements.txt
python analysis/analyze.py --assembly analysis/demo/assembly.fasta --checkm2 analysis/demo/quality_report.tsv --outdir demo-results --synthetic
python -m pytest -q tests/test_analysis.py
Rscript -e 'install.packages(c("tidyverse","testthat"), repos="https://cloud.r-project.org")'
Rscript tests/test_visualize.R
Rscript analysis/R/visualize.R analysis/demo/assembly.fasta analysis/demo/quality_report.tsv r-demo-results --synthetic
```

Expected: 3 contigs, 2000 bp, N50 1000 bp, L50 1; selected synthetic_A and synthetic_B. Median completeness 91%, median contamination 4%. Inspect the Markdown reports and four R PNGs. CI artifacts are available from successful workflow runs. These are invented observations, not thesis results. Use fresh output directories.
