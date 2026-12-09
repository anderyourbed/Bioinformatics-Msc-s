process ANNOTATE {
    conda "${projectDir}/environments/anotacion_env.yml"
    publishDir "${params.outdir}/annotation", mode: 'copy'
    input:
    path bins
    path kraken_db
    path bakta_db
    output:
    path 'annotation'
    script:
    """
    mkdir annotation
    for mag in "${bins}"/*.fa; do
      name=\$(basename "\$mag" .fa)
      kraken2 --db "${kraken_db}" --threads ${task.cpus} --use-names --report "annotation/\${name}.report" "\$mag" > "annotation/\${name}.kraken"
      bakta --db "${bakta_db}" --threads ${task.cpus} --skip-sorf --output "annotation/\${name}" --prefix "\$name" "\$mag"
    done
    """
    stub:
    """
    mkdir annotation; touch annotation/bin.report
    """
}
