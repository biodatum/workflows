#!/usr/bin/env nextflow
// Curated variant panels: the same steps for any topic; a new topic is a new panel TSV.
include { VARIANTS_RESOLVESITES } from './modules/biodatum/variants/resolvesites/main'
include { VARIANTS_GENOTYPEGVCF } from './modules/biodatum/variants/genotypegvcf/main'
include { VARIANTS_COUNTLONG } from './modules/biodatum/variants/countlong/main'
include { VARIANTS_HAPLOTYPES } from './modules/biodatum/variants/haplotypes/main'
include { PANEL_REPORT }        from './modules/local/panel/report/main'
include { PANEL_TRUTH_CHECK }   from './modules/local/panel/truth_check/main'

workflow {
    ['panels', 'dbsnp', 'gvcf', 'long_aln', 'mask'].each { if (!params[it]) error "Missing --${it} (see README.md, or use -profile test)" }

    panels   = Channel.fromPath(params.panels, checkIfExists: true).map { [ [id: it.baseName], it ] }
    gvcf     = [ file(params.gvcf, checkIfExists: true), file(params.gvcf + '.tbi', checkIfExists: true) ]
    long_aln = [ file(params.long_aln, checkIfExists: true), file(params.long_aln + (params.long_aln.endsWith('.cram') ? '.crai' : '.bai'), checkIfExists: true) ]
    mask     = file(params.mask, checkIfExists: true)

    VARIANTS_RESOLVESITES( panels, file(params.dbsnp, checkIfExists: true) )
    sites = VARIANTS_RESOLVESITES.out.sites
    VARIANTS_GENOTYPEGVCF( sites, gvcf )
    VARIANTS_COUNTLONG( sites, long_aln, params.ref ? file(params.ref, checkIfExists: true) : [] )
    VARIANTS_HAPLOTYPES( panels.join(sites).join(VARIANTS_COUNTLONG.out.reads) )
    PANEL_REPORT( panels.join(sites).join(VARIANTS_GENOTYPEGVCF.out.genotypes).join(VARIANTS_COUNTLONG.out.counts), mask )
    if (params.truth_vcf) {
        PANEL_TRUTH_CHECK( PANEL_REPORT.out.table, [ file(params.truth_vcf, checkIfExists: true), file(params.truth_vcf + '.tbi', checkIfExists: true) ], mask )
    }

    Channel.topic('versions')
        .map { process, tool, version -> "${process.tokenize(':')[-1]}:\n    ${tool}: ${version}\n" }
        .unique()
        .collectFile(name: 'versions.yml', storeDir: "${params.outdir}/pipeline_info", sort: true)
}
