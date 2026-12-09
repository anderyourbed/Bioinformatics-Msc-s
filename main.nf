nextflow.enable.dsl=2
include { FILTER } from './modules/filter'
include { ASSEMBLE } from './modules/assembly'
include { POLISH } from './modules/polish'
include { COVERAGE } from './modules/coverage'
include { METABAT } from './modules/metabat'
include { CONCOCT } from './modules/concoct'
include { CONSENSUS } from './modules/consensus'
include { QUALITY } from './modules/quality'
include { TAXONOMY } from './modules/taxonomy'
include { ANNOTATE } from './modules/annotation'
workflow {
    if (!(params.threads.toString() ==~ /[1-9][0-9]*/)) error 'Threads must be a positive integer'
    for (key in ['reads','checkm_db','gtdb_db','kraken_db','bakta_db']) {
        if (!params[key]) error "Missing --${key}"
    }
    reads = Channel.value(file(params.reads, checkIfExists: true))
    checkm = Channel.value(file(params.checkm_db, checkIfExists: true))
    gtdb = Channel.value(file(params.gtdb_db, checkIfExists: true))
    kraken = Channel.value(file(params.kraken_db, checkIfExists: true))
    bakta = Channel.value(file(params.bakta_db, checkIfExists: true))
    FILTER(reads)
    ASSEMBLE(FILTER.out)
    POLISH(FILTER.out, ASSEMBLE.out)
    COVERAGE(FILTER.out, POLISH.out)
    METABAT(POLISH.out, COVERAGE.out)
    CONCOCT(POLISH.out, COVERAGE.out)
    CONSENSUS(POLISH.out, METABAT.out, CONCOCT.out)
    QUALITY(CONSENSUS.out, checkm)
    TAXONOMY(CONSENSUS.out, gtdb)
    ANNOTATE(CONSENSUS.out, kraken, bakta)
}
