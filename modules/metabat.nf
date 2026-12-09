process METABAT {
    conda "${projectDir}/environments/ont_prueba1.yml"
    publishDir "${params.outdir}/metabat", mode: 'copy'
    input:
    path assembly
    tuple path(bam), path(bai)
    output:
    path 'metabat'
    script:
    """
    mkdir metabat
    jgi_summarize_bam_contig_depths --outputDepth depth.txt --percentIdentity 85 --minContigLength 1500 --minContigDepth 1.0 --referenceFasta "${assembly}" "${bam}"
    metabat2 -i "${assembly}" -a depth.txt -o metabat/bin -m 1500
    """
    stub:
    """
    mkdir metabat; touch metabat/bin.1.fa
    """
}
