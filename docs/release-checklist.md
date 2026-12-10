# Release candidate checklist

Target: portfolio-v2; no tag, release or merge authorized.

## Reproducibility
Build each of the five pipeline images with `docker build --build-arg ENV_NAME=ont_prueba1 --build-arg USE_LOCK=1 -f containers/Dockerfile -t locked:local .` (substitute the environment name). CI compares explicit package URLs against the committed linux-64 lock. This does not establish bit-identical images: the base tag is not digest-pinned and the original locks lack package hashes. Check CPU compatibility, especially CheckM2's x86 microarchitecture constraint. Benchmark-only environments are not locked.

## Real-read smoke
Source: https://epi2me.nanoporetech.com/notebooks/Metagenomic_classification_tutorial.html
The tutorial provides a small extract of a real MinION ZymoBIOMICS mock community run (reported archive size 1,300,075 bytes). It is not simulated reads and is not the environmental thesis sample. Record source URL and SHA256; gzip integrity and locally computed hashes do not substitute for an independently published checksum. Run Filtlong twice and compare byte output, report NanoStat before and after. No assembly, binning or taxonomic accuracy claim follows from this test.

## Release gates
- Inspect locked rebuild and real-read CI results and artifacts.
- Confirm all regression workflows pass at release commit.
- Verify non-root SIF execution on target HPC.
- Run full metagenomic workflow with adequate coverage and versioned reference databases; record resource usage and independent scientific checks.
- Review code/data ownership, license and thesis attribution.
- Obtain maintainer approval before tagging or merging.
