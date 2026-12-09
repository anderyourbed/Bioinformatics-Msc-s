process ASSEMBLE {
    conda "${projectDir}/environments/ont_prueba2.yml"
    publishDir "${params.outdir}/assembly", mode: 'copy'
    input:
    path reads
    output:
    path 'assembly.fasta'
    script:
    """
    raven --threads ${task.cpus} "${reads}" > assembly.fasta
    test -s assembly.fasta
    """
    stub:
    """
    touch assembly.fasta
    """
}
