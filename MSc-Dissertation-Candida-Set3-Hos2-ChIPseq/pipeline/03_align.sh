#!/bin/bash
set -euo pipefail
# 03_align.sh — Genome indexing & Bowtie2 alignment (Section 2.3)
# Reference: GCF_000182965.3, Bowtie2 2.5.2

FASTA="reference/GCF_000182965.3_ASM18296v3_genomic.fna"
INDEX="reference/candida_index"

mkdir -p reference aligned

# Download reference if missing
if [[ ! -f "$FASTA" ]]; then
  echo "Reference not found, downloading..."
  echo "See reference/README.md for manual alternative"
  wget -P reference/ https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/182/965/GCF_000182965.3_ASM18296v3/GCF_000182965.3_ASM18296v3_genomic.fna.gz
  gunzip -f reference/GCF_000182965.3_ASM18296v3_genomic.fna.gz
fi

if [[ ! -f "${INDEX}.1.bt2" ]]; then
  echo "== Building Bowtie2 index =="
  bowtie2-build "$FASTA" "$INDEX"
else
  echo "== Bowtie2 index exists: ${INDEX}.*.bt2 =="
fi

echo ""
echo "== Aligning each sample (single-end, default params) =="

# Mapping of SRA -> alignment
# Uses config/samples.tsv for reference but aligns all data/*.fastq.gz

for fq in data/*.fastq.gz; do
  base=$(basename "$fq" .fastq.gz)
  sam="aligned/${base}.sam"
  if [[ -f "$sam" ]]; then
    echo "  $base already aligned — skipping"
    continue
  fi
  echo "-> bowtie2 -x $INDEX -U $fq -S $sam"
  bowtie2 -x "$INDEX" -U "$fq" -S "$sam" 2> "aligned/${base}_bowtie2.log"
  echo "   log: aligned/${base}_bowtie2.log"
  # Show alignment rate summary
  grep "overall alignment rate" "aligned/${base}_bowtie2.log" || true
done

echo ""
echo "Alignment complete. SAM files in aligned/:"
ls -lh aligned/*.sam
echo ""
echo "Next: bash pipeline/04_bam_process.sh"
