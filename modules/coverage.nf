process COVERAGE {
    conda "${projectDir}/environments/ont_prueba1.yml"
    publishDir "${params.outdir}/coverage", mode: 'copy'
    input:
    path reads
    path assembly
    output:
    tuple path('coverage.bam'), path('coverage.bam.bai')
    script:
    """
    minimap2 -ax map-ont -t ${task.cpus} "${assembly}" "${reads}" | samtools sort -o coverage.bam
    samtools index coverage.bam
    """
    stub:
    """
    touch coverage.bam coverage.bam.bai
    """
}
