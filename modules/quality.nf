process QUALITY {
    conda "${projectDir}/environments/juez_checkm2.yml"
    publishDir "${params.outdir}/quality", mode: 'copy'
    input:
    path bins
    path db
    output:
    path 'quality'
    script:
    """
    checkm2 predict --threads ${task.cpus} --input "${bins}" -x fa --output-dir quality --database_path "${db}"
    """
    stub:
    """
    mkdir quality; touch quality/quality_report.tsv
    """
}
