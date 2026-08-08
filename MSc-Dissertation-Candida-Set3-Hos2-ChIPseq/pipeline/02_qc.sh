#!/bin/bash
set -euo pipefail
# 02_qc.sh — Quality control (Section 2.2)
# FastQC v0.11.9 + MultiQC v1.18, no trimming (as per dissertation)

echo "== [02] FastQC per sample =="
mkdir -p qc/fastqc

fastqc data/*.fastq.gz -o qc/fastqc --threads 4

echo ""
echo "== Aggregating with MultiQC =="
multiqc qc/fastqc -o qc/ --force

echo ""
echo "QC done:"
ls -lh qc/fastqc/
echo ""
echo "Open: qc/multiqc_report.html in browser"
echo "Per dissertation: no adapter trimming applied (no contamination, preserve depth)"
echo ""
echo "Next: bash pipeline/03_align.sh"
