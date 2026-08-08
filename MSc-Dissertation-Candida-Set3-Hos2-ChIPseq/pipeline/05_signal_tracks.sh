#!/bin/bash
set -euo pipefail
# 05_signal_tracks.sh — Normalised bigWig generation (Section 2.5)
# deepTools bamCoverage, CPM normalisation, bin 50bp

echo "== [05] Generating CPM-normalised bigWig tracks =="
mkdir -p tracks

for bam in aligned/*_sorted.bam; do
  [[ -e "$bam" ]] || continue
  base=$(basename "$bam" _sorted.bam)
  bw="tracks/${base}.bw"
  if [[ -f "$bw" ]]; then
    echo "  $base.bw exists — skipping"
    continue
  fi
  echo "-> bamCoverage -b $bam -o $bw --normalizeUsing CPM --binSize 50"
  bamCoverage -b "$bam" -o "$bw" --normalizeUsing CPM --binSize 50
  echo "   ✓ $bw"
done

echo ""
echo "Tracks ready in tracks/:"
ls -lh tracks/*.bw
echo ""
echo "Visualise in IGV: load tracks/*.bw alongside peaks/*_common_peaks.bed"
echo ""
echo "Next: bash pipeline/06_peak_calling.sh"
