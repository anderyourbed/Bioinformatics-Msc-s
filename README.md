# Long-read metagenomics | Bioinformatics MSc portfolio

Research software portfolio by Anderson Sobrino, MSc Bioinformatics, Leipzig, Germany.

[![Bash](https://github.com/anderyourbed/Bioinformatics-Msc-s/actions/workflows/validate.yml/badge.svg?branch=portfolio-v2)](https://github.com/anderyourbed/Bioinformatics-Msc-s/actions/workflows/validate.yml?query=branch%3Aportfolio-v2)
[![Nextflow](https://github.com/anderyourbed/Bioinformatics-Msc-s/actions/workflows/nextflow.yml/badge.svg?branch=portfolio-v2)](https://github.com/anderyourbed/Bioinformatics-Msc-s/actions/workflows/nextflow.yml?query=branch%3Aportfolio-v2)
[![Containers](https://github.com/anderyourbed/Bioinformatics-Msc-s/actions/workflows/containers.yml/badge.svg?branch=portfolio-v2)](https://github.com/anderyourbed/Bioinformatics-Msc-s/actions/workflows/containers.yml?query=branch%3Aportfolio-v2)
[![Python](https://github.com/anderyourbed/Bioinformatics-Msc-s/actions/workflows/analysis.yml/badge.svg?branch=portfolio-v2)](https://github.com/anderyourbed/Bioinformatics-Msc-s/actions/workflows/analysis.yml?query=branch%3Aportfolio-v2)
[![R](https://github.com/anderyourbed/Bioinformatics-Msc-s/actions/workflows/r-analysis.yml/badge.svg?branch=portfolio-v2)](https://github.com/anderyourbed/Bioinformatics-Msc-s/actions/workflows/r-analysis.yml?query=branch%3Aportfolio-v2)

**Development release candidate — not validated for production.**

A single-sample long-read metagenomics workflow derived from MSc research, with independent Python and R reporting. Portfolio extensions were developed with AI assistance; original thesis branches are preserved.

### Quick start: synthetic analysis

Clone the development branch and run the [demonstration guide](docs/demo.md). No sequencing databases are needed for this example. Expected N50: 1,000 bp; L50: 1; two of five synthetic MAG rows pass screening.

### Validation and release

See the [technical and scientific audit](docs/audit.md) and [release candidate notes](CHANGELOG.md). Badges reflect CI checks, not biological validation. No software license has been granted pending ownership review.

## Projects

- [ONT metagenomics pipeline](scripts/pipeline.sh): read filtering, Raven assembly, Racon polishing, consensus binning, CheckM2 quality assessment and taxonomic/functional annotation.
- [Comparative benchmarking](scripts/benchmark.sh): Filtlong vs Chopper, Flye vs Raven, polishing iterations, binning and annotation alternatives.

## Nextflow DSL2 (development implementation)

The single-sample metagenomics pipeline is also available as [main.nf](main.nf), with ten independent processes under [modules/](modules/). The original Bash scripts remain unchanged. MetaBAT2 and CONCOCT can run independently after coverage calculation; consensus bins feed quality assessment, taxonomy and annotation. All consensus bins are annotated, not just high-quality bins.

Install Java 17 and Nextflow 24.10.4 (the CI target), plus Conda. Use compatible reference databases and Linux x86-64. Nextflow creates its own environments from the existing YAML manifests.

```bash
nextflow run main.nf -profile conda \
  --reads /path/reads.fastq.gz \
  --checkm_db /path/checkm2.dmnd \
  --gtdb_db /path/gtdb \
  --kraken_db /path/kraken2 \
  --bakta_db /path/bakta \
  --threads 8 --outdir results-nextflow
```

Use a new output directory for a new analysis. To resume an interrupted run, retain the work directory and .nextflow cache and repeat the command with -resume. CPU allocation is configurable; memory and HPC profiles are not yet tuned. Database paths are staged as task inputs. Reference database releases and package versions still need to be locked.

Run `bash tests/test_nextflow.sh` to exercise workflow wiring with stub outputs and dummy databases. This does not execute the biological tools or validate scientific results. The Nextflow implementation is experimental until tested with real data and resolved Conda environments. The benchmarking script has not been migrated.

## Container execution (experimental)

The Docker and Apptainer profiles use five images shared by the ten Nextflow processes. Images are built from the same unpinned Conda manifests; they are not yet published or validated as a complete set. The Miniforge base tag is a development choice, not a historical thesis dependency.

### Docker

Install Docker and ensure your account can run it. From the repository root:

```bash
bash scripts/build_images.sh
```

Repeat the Nextflow command above with `-profile docker` instead of `-profile conda`. Do not combine runtime profiles. The default local image names are biocareer/metagenomics-ENV:dev. Override IMAGE_PREFIX and IMAGE_TAG during builds and pass matching --image_prefix and --image_tag at runtime.

### Apptainer

On a Docker-capable build host, tag and push the five images to a registry you control (authentication and publication are your responsibility). No registry images are supplied by this repository. On an Apptainer host, set IMAGE_PREFIX and IMAGE_TAG to those published images and run:

```bash
bash scripts/build_sif.sh /absolute/path/sif
```

Repeat the Nextflow command with `-profile apptainer --sif_dir /absolute/path/sif`. Alternatively, omit --sif_dir and supply the published image prefix and tag to let Nextflow retrieve images. Ensure the work directory, input reads and database paths are accessible inside containers; site-specific bind settings may be necessary. No SLURM executor is configured yet.

### Container validation

`python3 tests/test_container_config.py` checks the mapping between processes and environment manifests. The Container configuration CI workflow also parses both Nextflow profiles. Its optional manually dispatched Docker smoke job builds one image and checks selected executables. It does not test all five images or run Apptainer. Manual dispatch may require the workflow to exist on the default branch; until then the documented local build is the alternative.

Reference databases are deliberately excluded from image builds. Record image digests, exact package versions and database checksums after successful validation. Mutable development tags and unpinned dependencies do not guarantee exact reproducibility.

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

## Installation (Linux x86-64)

Install Miniforge or Conda, then clone the development branch:

```bash
git clone --branch portfolio-v2 https://github.com/anderyourbed/Bioinformatics-Msc-s.git
cd Bioinformatics-Msc-s
bash scripts/install_envs.sh
```

The eight [environment manifests](environments/) use conda-forge and Bioconda with strict channel priority. Use a fresh Conda installation or remove conflicting environment names only after backing them up. These are unpinned dependency specifications, not verified historical thesis environments or lockfiles. Package resolution and command compatibility must still be tested.

| Environment | Purpose |
| --- | --- |
| ont_prueba1 | Filtlong, NanoStat, Flye, minimap2, SAMtools, MetaBAT2, DAS Tool |
| ont_prueba2 | Chopper, NanoStat, Raven, minimap2, Racon, CONCOCT |
| juez_quast | MetaQUAST |
| juez_checkm2 | CheckM2 |
| anotacion_env | Kraken2, Bakta |
| busco_env | BUSCO |
| gtdbtk_env | GTDB-Tk |
| prokka_env | Prokka |

### Reference databases

Install compatible Kraken2 and Bakta databases and set KRAKEN2_DB and BAKTA_DB as shown above. Configure GTDBTK_DATA_PATH to the matching GTDB-Tk reference release. Install the CheckM2 database using the installed version's database command and configure its documented location. BUSCO requires the bacteria_odb10 lineage used in the original benchmark; verify availability and record the release. Prokka may require database setup depending on the package. Consult each tool's official documentation for version-specific setup. Record database releases and checksums separately; Conda does not lock reference databases.

### Freeze a successfully tested installation

```bash
bash scripts/export_envs.sh locks
```

This exports explicit platform-specific package specifications. Recreate a tested environment with `conda create --name ENV_NAME --file locks/ENV_NAME.explicit.txt`. Review exported URLs for credentials before sharing. No lockfiles are claimed until installation and testing succeed.

### Environment checks

Run `python3 tests/test_environments.py` to check manifest structure and package coverage for the known workflow commands. CI runs this alongside the CLI tests. These static checks do not install or execute bioinformatics packages.

## Python analysis

The independent [analysis CLI](analysis/analyze.py) calculates contig count, total length, largest contig, mean, median, N50 and L50 from an uncompressed DNA FASTA. It reads a CheckM2 TSV containing Name, Completeness and Contamination. It ranks MAGs by completeness minus five times contamination (a descriptive heuristic) and screens them using configurable thresholds (default completeness >=90%, contamination <5%). This is not MIMAG high-quality certification, which requires additional evidence.

Use Python 3.11 in a fresh virtual environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r analysis/requirements.txt
python analysis/analyze.py --assembly analysis/demo/assembly.fasta --checkm2 analysis/demo/quality_report.tsv --outdir demo-results --synthetic
python -m pytest -q tests/test_analysis.py
```

The demo is entirely synthetic. Expected N50 is 1000 bp, L50 is 1, total length is 2000 bp, and two of five artificial MAG rows pass the default screen. Outputs are assembly_metrics.tsv, mag_quality.tsv, selected_mags.tsv and report.md. The CI workflow uploads these as a synthetic-analysis-report artifact.

For real data, substitute results-nextflow/polish/polished.fasta and results-nextflow/quality/quality/quality_report.tsv and omit --synthetic. Use a new output directory. The CLI is a separate postprocessing step; it does not modify the workflow or remove MAG files. No biological validation is implied by synthetic tests. The direct Python dependencies are pinned, but transitive dependencies are not locked.

## R scientific visualization

The [R module](analysis/R/README.md) uses tidyverse and ggplot2 to independently calculate assembly statistics, screen MAGs, generate four figures and produce a Markdown report with session information. It reuses the synthetic Python fixtures. Run `Rscript analysis/R/visualize.R analysis/demo/assembly.fasta analysis/demo/quality_report.tsv r-demo-results --synthetic` after installing the documented dependencies. GitHub Actions runs testthat checks and uploads the demonstration report. No inferential or biological claims are made from synthetic data.

## Research and limitations

The workflow derives from MSc thesis research on anaerobic bioreactor metagenomics. Benchmark conclusions are dataset-specific. N50 alone does not establish assembly accuracy; BUSCO lineage choice and MAG quality thresholds require review. No raw research data or unverified result files are included.

## Original work

- [Original pipeline branch](https://github.com/anderyourbed/Bioinformatics-Msc-s/tree/Thesis-pipeline)
- [Original comparison branch](https://github.com/anderyourbed/Bioinformatics-Msc-s/tree/Thesis-comparison)

## Roadmap

Pin dependencies and databases, validate commands on public data, add automated quality filtering, record runtime and memory, expand integration tests and validate Nextflow and container execution. Licensing is pending confirmation of research software ownership.
