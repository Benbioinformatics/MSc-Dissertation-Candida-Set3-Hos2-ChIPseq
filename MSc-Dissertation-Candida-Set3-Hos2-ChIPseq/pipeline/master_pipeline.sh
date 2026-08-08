#!/bin/bash
set -euo pipefail
# master_pipeline.sh — Run full reproducible analysis end-to-end
# Mirrors Figure 2.1 & Appendix 2. Logs each step.

START=$(date)
echo "=========================================="
echo " Candida SET3C ChIP-seq Master Pipeline"
echo " Started: $START"
echo "=========================================="
echo ""

# Ensure executable
chmod +x pipeline/*.sh

echo ">>> [00] Setup"
bash pipeline/00_setup.sh | tee logs_00_setup.log

echo ""
echo ">>> [01] Download"
bash pipeline/01_download.sh | tee logs_01_download.log

echo ""
echo ">>> [02] QC"
bash pipeline/02_qc.sh | tee logs_02_qc.log

echo ""
echo ">>> [03] Align"
bash pipeline/03_align.sh | tee logs_03_align.log

echo ""
echo ">>> [04] BAM process"
bash pipeline/04_bam_process.sh | tee logs_04_bam.log

echo ""
echo ">>> [05] Signal tracks"
bash pipeline/05_signal_tracks.sh | tee logs_05_tracks.log

echo ""
echo ">>> [06] Peak calling"
bash pipeline/06_peak_calling.sh | tee logs_06_peaks.log

echo ""
echo ">>> [07] Reproducible peaks"
bash pipeline/07_reproducible_peaks.sh | tee logs_07_reproducible.log

echo ""
echo ">>> [08] Annotation"
bash pipeline/08_annotation.sh | tee logs_08_annotation.log

END=$(date)
echo ""
echo "=========================================="
echo " Pipeline complete!"
echo " Started: $START"
echo " Finished: $END"
echo "=========================================="
echo ""
echo "Key outputs:"
echo "  peaks/set3_common_peaks.bed (810 expected)"
echo "  peaks/hos2_common_peaks.bed (1819 expected)"
echo "  peaks/shared_set3_hos2.bed (745 expected)"
echo "  results/set3_gene_list.txt / results/hos2_gene_list.txt"
echo "  tracks/*.bw (IGV)"
echo "  qc/multiqc_report.html"
echo ""
echo "Next: Visualise in IGV, run Enrichr on results/*_gene_list.txt"
