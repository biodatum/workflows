// Short-read genotype of every panel site, read from the GVCF so that homozygous-reference sites are covered.
// Methods: Panel sites were genotyped from the single-sample GATK GVCF (including reference blocks) with a custom Python script
//   (genotype_gvcf.py, biodatum/workflows) using pysam (https://github.com/pysam-developers/pysam).
// Command line:
//   genotype_gvcf.py <sites.tsv> <sample.g.vcf.gz> <prefix>.short.tsv
process PANEL_GENOTYPE_GVCF {
    tag "${meta.id}"
    label 'process_single'

    conda "${moduleDir}/environment.yml"
    container "${workflow.containerEngine in ['singularity', 'apptainer'] ? 'https://depot.galaxyproject.org/singularity/pysam:0.23.3--py312hf5ad864_3' : 'quay.io/biocontainers/pysam:0.23.3--py312hf5ad864_3'}"

    input:
    tuple val(meta), path(sites)
    tuple path(gvcf), path(tbi)

    output:
    tuple val(meta), path("${prefix}.short.tsv"), emit: genotypes
    tuple val("${task.process}"), val('pysam'), eval("python -c 'import pysam; print(pysam.__version__)'"), emit: versions, topic: versions

    script:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    genotype_gvcf.py ${sites} ${gvcf} ${prefix}.short.tsv
    """

    stub:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    touch ${prefix}.short.tsv
    """
}
