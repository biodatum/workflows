// Public-data test only: short-read panel genotypes against a benchmark truth set.
// Methods: Panel genotypes of HG002 were compared with the Genome in a Bottle benchmark v4.2.1 (Wagner et al. 2022, Cell Genomics) inside its
//   high-confidence regions (truth_check.py, biodatum/workflows; pysam); a site without a benchmark record there was taken as homozygous reference.
// Command line:
//   truth_check.py <prefix>.panel.tsv <truth.vcf.gz> <benchmark.bed> <prefix>.truth.tsv
process PANEL_TRUTH_CHECK {
    tag "${meta.id}"
    label 'process_single'

    conda "${moduleDir}/environment.yml"
    container "${workflow.containerEngine in ['singularity', 'apptainer'] ? 'https://depot.galaxyproject.org/singularity/pysam:0.23.3--py312hf5ad864_3' : 'quay.io/biocontainers/pysam:0.23.3--py312hf5ad864_3'}"

    input:
    tuple val(meta), path(table)
    tuple path(truth), path(tbi)
    path(bed)

    output:
    tuple val(meta), path("${prefix}.truth.tsv"), emit: result
    tuple val("${task.process}"), val('pysam'), eval("python -c 'import pysam; print(pysam.__version__)'"), emit: versions, topic: versions

    script:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    truth_check.py ${table} ${truth} ${bed} ${prefix}.truth.tsv
    """

    stub:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    touch ${prefix}.truth.tsv
    """
}
