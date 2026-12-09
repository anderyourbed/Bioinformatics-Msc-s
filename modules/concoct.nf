process CONCOCT {
    conda "${projectDir}/environments/ont_prueba2.yml"
    publishDir "${params.outdir}/concoct", mode: 'copy'
    input:
    path assembly
    tuple path(bam), path(bai)
    output:
    path 'concoct_bins'
    script:
    """
    mkdir concoct_bins
    cut_up_fasta.py "${assembly}" -c 10000 -o 0 --merge_last -b contigs.bed > contigs.fa
    concoct_coverage_table.py contigs.bed "${bam}" > coverage.tsv
    concoct --composition_file contigs.fa --coverage_file coverage.tsv -b clustering/ -t ${task.cpus}
    merge_cutup_clustering.py clustering/clustering_gt1000.csv > merged.csv
    extract_fasta_bins.py "${assembly}" merged.csv --output_path concoct_bins/
    """
    stub:
    """
    mkdir concoct_bins; touch concoct_bins/1.fa
    """
}
