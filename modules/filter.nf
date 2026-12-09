process FILTER {
    conda "${projectDir}/environments/ont_prueba1.yml"
    publishDir "${params.outdir}/filter", mode: 'copy'
    input:
    path reads
    output:
    path 'clean.fastq'
    script:
    """
    filtlong --min_length 1000 --min_mean_q 9 "${reads}" > clean.fastq
    test -s clean.fastq
    """
    stub:
    """
    touch clean.fastq
    """
}
