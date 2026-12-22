#!/usr/bin/env bash
# Public GIAB HG002 slices around the panel sites (+-1 kb) and a GVCF of them. Needs samtools, bcftools, bedtools and gatk on PATH.
# Usage: download_data.sh <GRCh38 no-alt fasta, with .fai and .dict>
set -euo pipefail
ref=$(readlink -f "$1"); here=$(dirname "$(readlink -f "$0")"); mkdir -p "$here/data"; cd "$here/data"
G=https://giab.s3.amazonaws.com; T=$G/data/AshkenazimTrio/HG002_NA24385_son
SHORT=$T/NIST_HiSeq_HG002_Homogeneity-10953946/NHGRI_Illumina300X_AJtrio_novoalign_bams/HG002.GRCh38.60x.1.bam
LONG=$T/UCSC_Ultralong_OxfordNanopore_Promethion/HG002_GRCh38_ONT-UL_UCSC_20200508.phased.bam
TRUTH=$G/release/AshkenazimTrio/HG002_NA24385_son/NISTv4.2.1/GRCh38/HG002_GRCh38_1_22_v4.2.1_benchmark
grep -v '^#' ../dbsnp_panels.vcf | awk -v OFS='\t' '{print $1, $2-1001, $2+1000}' | sort -k1,1 -k2,2n | bedtools merge -i - > regions.bed
samtools view -b -M -L regions.bed -o short.raw.bam "$SHORT"
samtools view -b -M -L regions.bed -o HG002.ont_ul.panel_regions.bam "$LONG"
samtools index HG002.ont_ul.panel_regions.bam
# the GIAB short-read BAM has no read groups; GATK needs one
samtools addreplacerg -r ID:HG002 -r SM:HG002 -r PL:ILLUMINA -o HG002.illumina60x.panel_regions.bam short.raw.bam
samtools index HG002.illumina60x.panel_regions.bam
bcftools view -R regions.bed -Oz -o HG002.v4.2.1.panel_regions.vcf.gz "$TRUTH.vcf.gz"; bcftools index -t HG002.v4.2.1.panel_regions.vcf.gz
curl -sfSLO "${TRUTH}_noinconsistent.bed"
gatk HaplotypeCaller -R "$ref" -I HG002.illumina60x.panel_regions.bam -L regions.bed -ERC GVCF -O HG002.g.vcf.gz
rm -f short.raw.bam ./*.60x.1.bam.bai ./*.phased.bam.bai ./*_benchmark.vcf.gz.tbi
