process TAXONOMY {
    conda "${projectDir}/environments/gtdbtk_env.yml"
    publishDir "${params.outdir}/taxonomy", mode: 'copy'
    input:
    path bins
    path db
    output:
    path 'taxonomy'
    script:
    """
    export GTDBTK_DATA_PATH="${db}"
    gtdbtk classify_wf --genome_dir "${bins}" --out_dir taxonomy --extension fa --cpus ${task.cpus}
    """
    stub:
    """
    mkdir taxonomy; touch taxonomy/summary.tsv
    """
}
