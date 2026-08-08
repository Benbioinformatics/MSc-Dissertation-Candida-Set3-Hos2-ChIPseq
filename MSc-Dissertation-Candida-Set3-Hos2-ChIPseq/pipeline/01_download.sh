#!/bin/bash
set -euo pipefail
# 01_download.sh — Dataset retrieval (Section 2.1, Table 2.1)
# BioProject PRJNA167841, yeast-phase ChIP-seq, 30-32bp SE

SRA_IDS=(
  SRR503448  # Set3 Input
  SRR503449  # Set3 Rep1
  SRR503450  # Set3 Rep2
  SRR503451  # Set3 Rep3
  SRR503455  # Hos2 Input
  SRR503456  # Hos2 Rep1
  SRR503457  # Hos2 Rep2
)

mkdir -p data

echo "== [01] Downloading SRA datasets (PRJNA167841) =="

for SRR in "${SRA_IDS[@]}"; do
  echo ""
  echo "-> Processing $SRR"
  if [[ -f "data/${SRR}.fastq.gz" ]]; then
    echo "   Already exists: data/${SRR}.fastq.gz — skipping"
    continue
  fi
  echo "   prefetch $SRR"
  prefetch "$SRR" --max-size 50G

  echo "   fasterq-dump $SRR"
  fasterq-dump "$SRR" -O data/ --threads 4

  # fasterq-dump may output .fastq (uncompressed)
  if [[ -f "data/${SRR}.fastq" ]]; then
    echo "   gzip data/${SRR}.fastq"
    gzip -f "data/${SRR}.fastq"
  fi

  # Also try SRA cache location fallback
  if [[ -f "${SRR}.fastq.gz" ]]; then
    mv "${SRR}.fastq.gz" data/
  fi

  echo "   ✓ data/${SRR}.fastq.gz ready"
done

echo ""
echo "All downloads complete. Files in data/:"
ls -lh data/*.fastq.gz
echo ""
echo "Next: bash pipeline/02_qc.sh"
