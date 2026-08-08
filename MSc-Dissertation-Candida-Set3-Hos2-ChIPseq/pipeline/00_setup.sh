#!/bin/bash
set -euo pipefail
# 00_setup.sh — create directory structure & check tools
# Appendix 2 implementation - Section 2.2

echo "== [00] Setting up project directories =="

mkdir -p data qc/fastqc aligned tracks peaks results reference docs

cat <<'INFO'
Expected structure:
  data/       - FASTQ files
  qc/         - FastQC/MultiQC
  reference/  - Genome FASTA/GFF + Bowtie2 index
  aligned/    - SAM/BAM files
  tracks/     - bigWig (CPM)
  peaks/      - MACS3 outputs
  results/    - Annotated gene lists
INFO

echo ""
echo "Checking tools..."
for tool in prefetch fasterq-dump fastqc multiqc bowtie2 bowtie2-build samtools bamCoverage macs3 bedtools R; do
  if command -v $tool >/dev/null 2>&1; then
    echo "  ✓ $tool found: $($tool --version 2>&1 | head -n1)"
  else
    echo "  ✗ $tool NOT found — install via: conda env create -f env/environment.yml"
  fi
done

echo ""
echo "Done. Next: bash pipeline/01_download.sh"
