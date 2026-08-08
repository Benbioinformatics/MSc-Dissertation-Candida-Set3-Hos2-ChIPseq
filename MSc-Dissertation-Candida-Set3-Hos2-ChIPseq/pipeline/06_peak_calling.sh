#!/bin/bash
set -euo pipefail
# 06_peak_calling.sh — MACS3 peak detection (Section 2.4)
# MACS3 v3.0.4, -g 1.45e7 -q 0.05 --nomodel --extsize 147, per-replicate ChIP vs Input

echo "== [06] MACS3 peak calling per replicate =="
mkdir -p peaks

# Define pairings: ChIP vs Input
# Set3 replicates vs SRR503448, Hos2 replicates vs SRR503455

declare -A PAIRS
PAIRS["SRR503449"]="SRR503448"  # Set3 Rep1 vs Set3 Input
PAIRS["SRR503450"]="SRR503448"  # Set3 Rep2
PAIRS["SRR503451"]="SRR503448"  # Set3 Rep3
PAIRS["SRR503456"]="SRR503455"  # Hos2 Rep1 vs Hos2 Input
PAIRS["SRR503457"]="SRR503455"  # Hos2 Rep2

for chip in "${!PAIRS[@]}"; do
  input=${PAIRS[$chip]}
  chip_bam="aligned/${chip}_sorted.bam"
  input_bam="aligned/${input}_sorted.bam"

  # Pretty names for output
  if [[ "$chip" == SRR503449 ]]; then name="set3_rep1"; fi
  if [[ "$chip" == SRR503450 ]]; then name="set3_rep2"; fi
  if [[ "$chip" == SRR503451 ]]; then name="set3_rep3"; fi
  if [[ "$chip" == SRR503456 ]]; then name="hos2_rep1"; fi
  if [[ "$chip" == SRR503457 ]]; then name="hos2_rep2"; fi

  out_narrow="peaks/${name}_peaks.narrowPeak"

  if [[ -f "$out_narrow" ]]; then
    echo "  $name already called — skipping"
    continue
  fi

  if [[ ! -f "$chip_bam" ]]; then
    echo "  WARNING: $chip_bam missing — run 04 first"
    continue
  fi

  echo "-> MACS3 $name: -t $chip_bam -c $input_bam"
  macs3 callpeak \
    -t "$chip_bam" \
    -c "$input_bam" \
    -f BAM \
    -g 1.45e7 \
    -n "$name" \
    --outdir peaks \
    --nomodel --extsize 147 \
    -q 0.05

  echo "   ✓ peaks/${name}_peaks.narrowPeak ($(wc -l < peaks/${name}_peaks.narrowPeak) peaks)"
done

echo ""
echo "Peak calling complete. Summary:"
for f in peaks/*_peaks.narrowPeak; do
  [[ -e "$f" ]] || continue
  echo "  $(basename $f): $(wc -l < $f) peaks"
done

echo ""
echo "Next: bash pipeline/07_reproducible_peaks.sh"
