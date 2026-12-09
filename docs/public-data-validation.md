# Public biological validation protocol

Candidate accession: ERR5363646 (from the original benchmark example; identity and suitability not yet verified). Retrieve ENA metadata before downloading. Require Oxford Nanopore, shotgun metagenomic library, single-end reads, public access, appropriate sample provenance and sufficient coverage. Reject unsuitable records.

```bash
curl --fail --location --get 'https://www.ebi.ac.uk/ena/portal/api/filereport' \
  --data-urlencode 'accession=ERR5363646' \
  --data-urlencode 'result=read_run' \
  --data-urlencode 'fields=run_accession,scientific_name,instrument_platform,library_strategy,library_source,library_layout,fastq_ftp,fastq_md5,fastq_bytes' \
  --data-urlencode 'format=tsv' > metadata.tsv
```

Inspect metadata and disk requirements; download only verified FASTQ URLs and check archive MD5. Record accession, metadata, checksum, tool versions, container image IDs, database releases and checksums. On a suitable Linux/HPC system run main.nf using the documented profile and all four compatible databases. Enable Nextflow trace, report and timeline. Record exit status and resource use. Compare Python and R metrics from the same assembly and CheckM2 table. Verify nonempty outputs, bin mapping and taxonomic consistency. Do not treat N50 or MAG screening alone as evidence of biological accuracy. A small subset can test execution but cannot establish full dataset performance. No dataset was downloaded or executed in this phase.

## Environment locks

Advanced CI exports explicit Linux package specifications and image inspection JSON per successful Docker build. These artifacts are evidence of resolution, not committed lockfiles. Review them before committing platform-specific locks; rebuild from explicit specs and verify checksums. Apptainer conversion is attempted separately after artifact export. No database or image is published to an external registry.
