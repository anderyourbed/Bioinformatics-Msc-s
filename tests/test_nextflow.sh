#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
printf '@read\nACGT\n+\nIIII\n' > reads.fastq
touch checkm.dmnd
mkdir gtdb kraken bakta
nextflow run "$root/main.nf" -profile test -stub-run --reads reads.fastq --checkm_db checkm.dmnd --gtdb_db gtdb --kraken_db kraken --bakta_db bakta --outdir "$tmp/results"
for f in filter/clean.fastq assembly/assembly.fasta polish/polished.fasta coverage/coverage.bam metabat/metabat/bin.1.fa concoct/concoct_bins/1.fa consensus/consensus_DASTool_bins/bin.fa quality/quality/quality_report.tsv taxonomy/taxonomy/summary.tsv annotation/annotation/bin.report; do
  test -f "$tmp/results/$f"
done

if nextflow run "$root/main.nf" -profile test -stub-run --threads 0 --reads reads.fastq --checkm_db checkm.dmnd --gtdb_db gtdb --kraken_db kraken --bakta_db bakta > invalid.log 2>&1; then
  echo "Invalid thread count accepted" >&2; exit 1
fi
grep -q 'Threads must be a positive integer' invalid.log
