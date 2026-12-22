#!/usr/bin/env nextflow
// Curated variant panels: the same steps for any topic; a new topic is a new panel TSV.
include { PANEL_RESOLVE_SITES } from './modules/local/panel/resolve_sites/main'
include { PANEL_GENOTYPE_GVCF } from './modules/local/panel/genotype_gvcf/main'
include { PANEL_COUNT_LONG }    from './modules/local/panel/count_long/main'
include { PANEL_HAPLOTYPES }    from './modules/local/panel/haplotypes/main'
include { PANEL_REPORT }        from './modules/local/panel/report/main'
include { PANEL_TRUTH_CHECK }   from './modules/local/panel/truth_check/main'

workflow {
    ['panels', 'dbsnp', 'gvcf', 'long_aln', 'mask'].each { if (!params[it]) error "Missing --${it} (see README.md, or use -profile test)" }

    panels   = Channel.fromPath(params.panels, checkIfExists: true).map { [ [id: it.baseName], it ] }
    gvcf     = [ file(params.gvcf, checkIfExists: true), file(params.gvcf + '.tbi', checkIfExists: true) ]
    long_aln = [ file(params.long_aln, checkIfExists: true), file(params.long_aln + (params.long_aln.endsWith('.cram') ? '.crai' : '.bai'), checkIfExists: true) ]
    mask     = file(params.mask, checkIfExists: true)

    PANEL_RESOLVE_SITES( panels, file(params.dbsnp, checkIfExists: true) )
    sites = PANEL_RESOLVE_SITES.out.sites
    PANEL_GENOTYPE_GVCF( sites, gvcf )
    PANEL_COUNT_LONG( sites, long_aln, params.ref ? file(params.ref, checkIfExists: true) : [] )
    PANEL_HAPLOTYPES( panels.join(sites).join(PANEL_COUNT_LONG.out.reads) )
    PANEL_REPORT( panels.join(sites).join(PANEL_GENOTYPE_GVCF.out.genotypes).join(PANEL_COUNT_LONG.out.counts), mask )
    if (params.truth_vcf) {
        PANEL_TRUTH_CHECK( PANEL_REPORT.out.table, [ file(params.truth_vcf, checkIfExists: true), file(params.truth_vcf + '.tbi', checkIfExists: true) ], mask )
    }

    Channel.topic('versions')
        .map { process, tool, version -> "${process.tokenize(':')[-1]}:\n    ${tool}: ${version}\n" }
        .unique()
        .collectFile(name: 'versions.yml', storeDir: "${params.outdir}/pipeline_info", sort: true)
}
