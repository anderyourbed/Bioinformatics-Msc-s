process CONSENSUS {
    conda "${projectDir}/environments/ont_prueba1.yml"
    publishDir "${params.outdir}/consensus", mode: 'copy'
    input:
    path assembly
    path metabat
    path concoct
    output:
    path 'consensus_DASTool_bins'
    script:
    """
    Fasta_to_Contig2Bin.sh -i "${metabat}" -e fa > metabat.tsv
    Fasta_to_Contig2Bin.sh -i "${concoct}" -e fa > concoct.tsv
    DAS_Tool -i metabat.tsv,concoct.tsv -l metabat,concoct -c "${assembly}" -o consensus -t ${task.cpus} --write_bins
    compgen -G 'consensus_DASTool_bins/*.fa' >/dev/null
    """
    stub:
    """
    mkdir consensus_DASTool_bins; touch consensus_DASTool_bins/bin.fa
    """
}
