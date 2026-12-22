// Positions and alleles of the panel rsIDs, taken from a local dbSNP VCF (no external lookup). Fails if an rsID is not found.
// Methods: Variant coordinates and alleles (GRCh38, plus strand) were obtained by matching the rsIDs of a curated panel against the
//   ID column of a local dbSNP build 138 VCF (GATK resource bundle) with awk.
// Command line:
//   awk '<match ID column against panel rsIDs>' <panel.tsv> <dbsnp.vcf> > <prefix>.sites.tsv
process PANEL_RESOLVE_SITES {
    tag "${meta.id}"
    label 'process_single'

    conda "${moduleDir}/environment.yml"
    container "${workflow.containerEngine in ['singularity', 'apptainer'] ? 'https://depot.galaxyproject.org/singularity/gawk:5.3.1' : 'quay.io/biocontainers/gawk:5.3.1'}"

    input:
    tuple val(meta), path(panel)
    path(dbsnp)

    output:
    tuple val(meta), path("${prefix}.sites.tsv"), emit: sites
    tuple val("${task.process}"), val('gawk'), eval("awk --version | sed -n '1s/GNU Awk \\([0-9.]*\\).*/\\1/p'"), emit: versions, topic: versions

    script:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    set -eo pipefail
    awk -F'\\t' -v OFS='\\t' 'NR==FNR{if(\$0 !~ /^#/ && \$2 != "rsid") w[\$2]=1; next} !/^#/ && (\$3 in w){print \$3,\$1,\$2,\$4,\$5}' ${panel} ${dbsnp} > ${prefix}.sites.tsv
    n_panel=\$(awk -F'\\t' '!/^#/ && \$2 != "rsid"{print \$2}' ${panel} | sort -u | wc -l)
    n_found=\$(cut -f1 ${prefix}.sites.tsv | sort -u | wc -l)
    [ "\$n_panel" -eq "\$n_found" ] || { echo "dbSNP has \$n_found of \$n_panel panel rsIDs" >&2; exit 1; }
    """

    stub:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    touch ${prefix}.sites.tsv
    """
}
