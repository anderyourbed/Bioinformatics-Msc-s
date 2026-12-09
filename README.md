# Long-read metagenomics | Bioinformatics MSc portfolio

Research software portfolio by Anderson Sobrino, MSc Bioinformatics, Leipzig, Germany.

## Projects

- [ONT metagenomics pipeline](scripts/pipeline.sh): read filtering, Raven assembly, Racon polishing, consensus binning, CheckM2 quality assessment and taxonomic/functional annotation.
- [Comparative benchmarking](scripts/benchmark.sh): Filtlong vs Chopper, Flye vs Raven, polishing iterations, binning and annotation alternatives.

## Running the workflows

Development version: not yet validated end-to-end. Use a fresh working directory and a new output path (existing output paths are rejected) and authorized or public FASTQ data. Bash, Conda and locally installed reference databases are required.

```bash
export KRAKEN2_DB=/path/to/kraken2
export BAKTA_DB=/path/to/bakta
bash scripts/pipeline.sh reads.fastq.gz results 16
bash scripts/benchmark.sh reads.fastq.gz 16
```

The benchmark writes to BENCHMARKS in the current directory. The pipeline annotates all consensus MAGs; review CheckM2 results before interpreting them.

## Automated validation

Run `bash tests/test_cli.sh` from the repository root. Tests check Bash syntax and rejection of missing arguments, missing input, invalid thread counts, missing database configuration and existing output directories. They use synthetic input and do not require bioinformatics tools. GitHub Actions runs these checks on pushes to portfolio-v2 and pull requests.

These checks do not establish scientific correctness or compatibility with particular tool versions. The full workflow still requires validation on public sequencing data and real databases.

## Dependencies

Existing Conda environments: ont_prueba1, ont_prueba2, juez_quast, juez_checkm2, anotacion_env. Tools include Filtlong, Chopper, NanoStat, Raven, Flye, MetaQUAST, minimap2, Racon, BUSCO, SAMtools, MetaBAT2, CONCOCT, DAS Tool, CheckM2, GTDB-Tk, Kraken2, Bakta and Prokka. Exact versions and database releases remain to be documented; this is not yet a reproducible installation recipe.

## Research and limitations

The workflow derives from MSc thesis research on anaerobic bioreactor metagenomics. Benchmark conclusions are dataset-specific. N50 alone does not establish assembly accuracy; BUSCO lineage choice and MAG quality thresholds require review. No raw research data or unverified result files are included.

## Original work

- [Original pipeline branch](https://github.com/anderyourbed/Bioinformatics-Msc-s/tree/Thesis-pipeline)
- [Original comparison branch](https://github.com/anderyourbed/Bioinformatics-Msc-s/tree/Thesis-comparison)

## Roadmap

Pin dependencies and databases, validate commands on public data, add automated quality filtering, record runtime and memory, expand integration tests and migrate to Nextflow. Licensing is pending confirmation of research software ownership.
