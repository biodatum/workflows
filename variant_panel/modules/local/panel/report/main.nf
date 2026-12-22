// One table per panel: genotypes from both read types, their agreement and the reliability flag. No interpretation is computed.
// Methods: Short-read genotypes and long-read allele counts were joined per variant and compared (an allele counted as present in long reads
//   at a fraction >= 0.2 with >= 8 reads); sites outside the per-base reliability mask were flagged (report.py, biodatum/workflows).
// Command line:
//   report.py <panel.tsv> <sites.tsv> <short.tsv> <long.tsv> <mask.bed> <prefix>.panel.tsv
process PANEL_REPORT {
    tag "${meta.id}"
    label 'process_single'

    conda "${moduleDir}/environment.yml"
    container "${workflow.containerEngine in ['singularity', 'apptainer'] ? 'https://depot.galaxyproject.org/singularity/pysam:0.23.3--py312hf5ad864_3' : 'quay.io/biocontainers/pysam:0.23.3--py312hf5ad864_3'}"

    input:
    tuple val(meta), path(panel), path(sites), path(short_tsv), path(long_tsv)
    path(mask)

    output:
    tuple val(meta), path("${prefix}.panel.tsv"), emit: table
    tuple val("${task.process}"), val('pysam'), eval("python -c 'import pysam; print(pysam.__version__)'"), emit: versions, topic: versions

    script:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    report.py ${panel} ${sites} ${short_tsv} ${long_tsv} ${mask} ${prefix}.panel.tsv
    """

    stub:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    touch ${prefix}.panel.tsv
    """
}
