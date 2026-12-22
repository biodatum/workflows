# variant_panel

Look up a curated list of variants in a genome: genotypes from short reads (GVCF), allele counts from long reads, whether the two agree,
a reliability flag, and haplotypes of grouped sites read directly from long reads. It does **not** interpret: that is the reader's job.

Status: in development (0.1.0dev). Learning material and research use, not a diagnostic tool.

## Try it (synthetic data, no genome needed)
    nextflow run variant_panel -profile test,mamba       # or test,conda / test,docker

The synthetic data contain the awkward cases: a site inside a GVCF reference block, a deletion, and long reads with an insertion next to an SNV.

Tests (module and pipeline): `nf-test test --profile +docker`

## Modules
The single-step modules (`variants/*`) come from [biodatum/nf-modules](https://github.com/biodatum/nf-modules), pinned in `modules.json`.
`modules/local` holds the glue that only makes sense here (`report`, `truth_check`).

## Public data: Genome in a Bottle HG002
    variant_panel/test_data/hg002/download_data.sh GRCh38_no_alt.fasta    # needs samtools, bcftools, bedtools, gatk
    nextflow run variant_panel -profile test_hg002,mamba

Downloads only slices around the panel sites. The long reads are older Nanopore data (2020) and noisy: expect few clean reads for haplotypes.

## Your own data
    nextflow run variant_panel -profile mamba --panels 'panels/*.tsv' --dbsnp dbsnp.vcf --gvcf sample.g.vcf.gz --long_aln sample.bam --mask reliable.bed

| Parameter | Meaning |
|---|---|
| `panels` | one or more panel TSVs (default: the two shipped) |
| `dbsnp` | dbSNP VCF with rsIDs (positions are never taken from memory or the web) |
| `gvcf` | single-sample GVCF with `.tbi`; a plain VCF would miss homozygous-reference sites |
| `long_aln` | long-read BAM (`.bai`) or CRAM (`.crai`, then also `--ref`) |
| `mask` | BED of regions you trust (for HG002: the GIAB benchmark regions) |
| `truth_vcf` | optional truth set, for testing |

## Panels
Tab-separated: `gene rsid haplotype_group allele_note source` (`.` = no group); lines starting with `#` are comments. A new topic is a new file.
`source` says how far the allele direction was checked: `confirmed`, `strand` (converted by us), `locus_only` (not confirmed) or `unsourced`.
Several rows are still `locus_only` or `unsourced`.

## Outputs
`<panel>.panel.tsv`, `<panel>.haplotypes.tsv`, `<panel>.truth.tsv` (with a truth set), `pipeline_info/versions.yml`.
**Results from your own genome are personal genetic data: keep them private.**

## Limits
No copy-number or structural variants; counting at indel sites in long reads is approximate; haplotypes need reads that span the whole group.
The container images are public BioContainers.
