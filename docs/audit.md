# Release candidate audit

## Evidence and scope

Static review of workflow orchestration, selected scientific modules, container configuration and analysis interfaces. CI history confirms Bash, Python, Nextflow stub and container configuration checks; R was pending at initial review. No real-data execution or comprehensive dependency installation was performed.

| Area | Finding | Release gate |
| --- | --- | --- |
| Nextflow | Single sample; stub tests exercise wiring only | Run real public reads and record tool versions |
| Binning | CONCOCT and MetaBAT feed DAS Tool; file extension and empty-bin behavior need real-tool checks | Validate output contracts |
| Annotation | All consensus bins annotated, regardless of quality | Document screening separately |
| GTDB-Tk | Reference compatibility and version-specific classify_wf options unresolved | Test matching release |
| Docker / Apptainer | Configuration checks only | Build five images, record digests, run both engines |
| Conda | Unpinned manifests | Resolve and export platform locks |
| Python / R | Synthetic descriptive metrics; no biological replicates | Cross-check outputs and test real reports |
| Science | N50 measures continuity, not accuracy; numerical MAG screening is not MIMAG certification | Review completeness, contamination, rRNA/tRNA and assembly evidence |
| Ownership | Original thesis code and AI-assisted extensions | Confirm rights before licensing or release |

Do not publish research data without authorization. Record dataset accession, database releases, checksums, parameters, runtime and memory. No production readiness claim is justified.

## Final validation attempt

The Docker smoke job is now opt-in via a push commit containing [validate-containers], allowing testing before merging to the default branch. It builds the ont_prueba1 image, checks selected executables and exports the installed package specification if successful. This is not a lock for the other seven environments. The Nextflow test now checks rejection of zero threads. Both build scripts are syntax-checked separately.

Compatibility gates: verify CONCOCT output suffixes and DAS Tool input mappings; check GTDB-Tk ANI screening options against the installed release; verify CheckM2 database compatibility and Bakta flags. Do not change scientific parameters solely to make stub tests pass. No real sequencing dataset or reference database has been installed in this review.
