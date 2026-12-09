process POLISH {
    conda "${projectDir}/environments/ont_prueba2.yml"
    publishDir "${params.outdir}/polish", mode: 'copy'
    input:
    path reads
    path assembly
    output:
    path 'polished.fasta'
    script:
    """
    minimap2 -x map-ont -t ${task.cpus} "${assembly}" "${reads}" > map.paf
    racon -t ${task.cpus} "${reads}" map.paf "${assembly}" > polished.fasta
    test -s polished.fasta
    """
    stub:
    """
    touch polished.fasta
    """
}
