#!/bin/bash
set -euo pipefail
# 04_bam_process.sh — SAM→BAM, sort, index (Section 2.3, SAMtools 1.19.2)

echo "== [04] BAM processing (SAM → BAM → sorted → indexed) =="
mkdir -p aligned

for sam in aligned/*.sam; do
  [[ -e "$sam" ]] || continue
  base=$(basename "$sam" .sam)
  bam="aligned/${base}.bam"
  sorted="aligned/${base}_sorted.bam"

  if [[ -f "${sorted}.bai" ]]; then
    echo "  $base already processed — skipping"
    continue
  fi

  echo "-> $base"
  echo "   samtools view -bS $sam > $bam"
  samtools view -bS "$sam" > "$bam"

  echo "   samtools sort $bam -o $sorted"
  samtools sort "$bam" -o "$sorted"

  echo "   samtools index $sorted"
  samtools index "$sorted"

  echo "   ✓ $sorted + .bai"
done

echo ""
echo "BAM stats:"
samtools flagstat aligned/SRR503449_sorted.bam 2>/dev/null | head -n 20 || true
ls -lh aligned/*_sorted.bam
echo ""
echo "Next: bash pipeline/05_signal_tracks.sh"
