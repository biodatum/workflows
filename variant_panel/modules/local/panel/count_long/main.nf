// Long-read allele counts per site and the allele carried by each read.
// Methods: Alleles were counted in the long-read alignments (mapping quality >= 20) at each panel site with a custom Python script
//   (count_long.py, biodatum/workflows) using pysam (https://github.com/pysam-developers/pysam).
// Command line:
//   count_long.py <sites.tsv> <sample.cram> <ref.fa> [args:20] <prefix>.long.tsv <prefix>.reads.tsv
process PANEL_COUNT_LONG {
    tag "${meta.id}"
    label 'process_single'

    conda "${moduleDir}/environment.yml"
    container "${workflow.containerEngine in ['singularity', 'apptainer'] ? 'https://depot.galaxyproject.org/singularity/pysam:0.23.3--py312hf5ad864_3' : 'quay.io/biocontainers/pysam:0.23.3--py312hf5ad864_3'}"

    input:
    tuple val(meta), path(sites)
    tuple path(aln), path(index)
    path(fasta)

    output:
    tuple val(meta), path("${prefix}.long.tsv"), emit: counts
    tuple val(meta), path("${prefix}.reads.tsv"), emit: reads
    tuple val("${task.process}"), val('pysam'), eval("python -c 'import pysam; print(pysam.__version__)'"), emit: versions, topic: versions

    script:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    count_long.py ${sites} ${aln} ${fasta ?: 'none'} ${task.ext.args ?: '20'} ${prefix}.long.tsv ${prefix}.reads.tsv
    """

    stub:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    touch ${prefix}.long.tsv
    touch ${prefix}.reads.tsv
    """
}
