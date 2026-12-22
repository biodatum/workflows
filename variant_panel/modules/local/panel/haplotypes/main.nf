// Haplotypes of the panel's haplotype groups, counted over reads that span all sites of a group.
// Methods: For sites in the same haplotype group, haplotypes were counted directly from long reads spanning all of them (haplotypes.py,
//   biodatum/workflows); no statistical phasing was used.
// Command line:
//   haplotypes.py <panel.tsv> <sites.tsv> <reads.tsv> <prefix>.haplotypes.tsv
process PANEL_HAPLOTYPES {
    tag "${meta.id}"
    label 'process_single'

    conda "${moduleDir}/environment.yml"
    container "${workflow.containerEngine in ['singularity', 'apptainer'] ? 'https://depot.galaxyproject.org/singularity/pysam:0.23.3--py312hf5ad864_3' : 'quay.io/biocontainers/pysam:0.23.3--py312hf5ad864_3'}"

    input:
    tuple val(meta), path(panel), path(sites), path(reads)

    output:
    tuple val(meta), path("${prefix}.haplotypes.tsv"), emit: haplotypes
    tuple val("${task.process}"), val('pysam'), eval("python -c 'import pysam; print(pysam.__version__)'"), emit: versions, topic: versions

    script:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    haplotypes.py ${panel} ${sites} ${reads} ${prefix}.haplotypes.tsv
    """

    stub:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    touch ${prefix}.haplotypes.tsv
    """
}
