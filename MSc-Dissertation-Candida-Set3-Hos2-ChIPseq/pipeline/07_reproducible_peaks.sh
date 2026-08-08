#!/bin/bash
set -euo pipefail
# 07_reproducible_peaks.sh — Reproducible binding regions (Section 2.6)
# BEDTools intersect across replicates: Set3 n=3, Hos2 n=2

echo "== [07] Intersecting replicates for high-confidence peaks =="
mkdir -p peaks

# Set3: peaks present in ALL 3 replicates
if [[ -f peaks/set3_rep1_peaks.narrowPeak && -f peaks/set3_rep2_peaks.narrowPeak && -f peaks/set3_rep3_peaks.narrowPeak ]]; then
  if [[ ! -f peaks/set3_common_peaks.bed ]]; then
    echo "-> Set3 intersect (3-way)"
    bedtools intersect -a peaks/set3_rep1_peaks.narrowPeak -b peaks/set3_rep2_peaks.narrowPeak | \
    bedtools intersect -a stdin -b peaks/set3_rep3_peaks.narrowPeak > peaks/set3_common_peaks.bed
    echo "   ✓ peaks/set3_common_peaks.bed: $(wc -l < peaks/set3_common_peaks.bed) peaks (expected 810)"
  else
    echo "  set3_common_peaks.bed exists — skipping"
  fi
else
  echo "  Set3 narrowPeak files missing — cannot intersect yet"
fi

# Hos2: peaks shared between BOTH replicates
if [[ -f peaks/hos2_rep1_peaks.narrowPeak && -f peaks/hos2_rep2_peaks.narrowPeak ]]; then
  if [[ ! -f peaks/hos2_common_peaks.bed ]]; then
    echo "-> Hos2 intersect (2-way)"
    bedtools intersect -a peaks/hos2_rep1_peaks.narrowPeak -b peaks/hos2_rep2_peaks.narrowPeak > peaks/hos2_common_peaks.bed
    echo "   ✓ peaks/hos2_common_peaks.bed: $(wc -l < peaks/hos2_common_peaks.bed) peaks (expected 1819)"
  else
    echo "  hos2_common_peaks.bed exists — skipping"
  fi
else
  echo "  Hos2 narrowPeak files missing — cannot intersect yet"
fi

# Comparative: shared vs specific
if [[ -f peaks/set3_common_peaks.bed && -f peaks/hos2_common_peaks.bed ]]; then
  echo ""
  echo "== Comparative Set3 vs Hos2 =="
  bedtools intersect -a peaks/set3_common_peaks.bed -b peaks/hos2_common_peaks.bed > peaks/shared_set3_hos2.bed
  bedtools intersect -a peaks/set3_common_peaks.bed -b peaks/hos2_common_peaks.bed -v > peaks/set3_specific.bed
  bedtools intersect -a peaks/hos2_common_peaks.bed -b peaks/set3_common_peaks.bed -v > peaks/hos2_specific.bed

  echo "  Shared (both):           $(wc -l < peaks/shared_set3_hos2.bed) (expected 745)"
  echo "  Set3-specific:           $(wc -l < peaks/set3_specific.bed)"
  echo "  Hos2-specific:           $(wc -l < peaks/hos2_specific.bed)"
  echo ""
  echo "  Summary for dissertation:"
  echo "    Set3 total reproducible: $(wc -l < peaks/set3_common_peaks.bed)"
  echo "    Hos2 total reproducible: $(wc -l < peaks/hos2_common_peaks.bed)"
  echo "    Overlap: $(wc -l < peaks/shared_set3_hos2.bed)"
fi

echo ""
echo "Next: bash pipeline/08_annotation.sh"
