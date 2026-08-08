#!/bin/bash
set -euo pipefail
# 08_annotation.sh — Peak sorting & gene annotation (Section 2.6)
# BEDTools closest + 1kb promoter approximation

echo "== [08] Annotating reproducible peaks to nearest genes =="

GENES="reference/genes_only.gff"
if [[ ! -f "$GENES" ]]; then
  echo "  $GENES not found."
  echo "  Run: grep -P \"\tgene\t\" reference/GCF_000182965.3_ASM18296v3_genomic.gff > reference/genes_only.gff"
  GENES="reference/GCF_000182965.3_ASM18296v3_genomic.gff"
  echo "  Falling back to $GENES"
fi

mkdir -p results peaks

for regulator in set3 hos2; do
  bed="peaks/${regulator}_common_peaks.bed"
  sorted="peaks/${regulator}_common_peaks_sorted.bed"
  annotated="results/${regulator}_annotated.txt"
  gene_list="results/${regulator}_gene_list.txt"

  if [[ ! -f "$bed" ]]; then
    echo "  $bed missing — skipping $regulator"
    continue
  fi

  echo "-> $regulator"
  echo "   sort -k1,1 -k2,2n $bed > $sorted"
  sort -k1,1 -k2,2n "$bed" > "$sorted"

  echo "   bedtools closest -a $sorted -b $GENES -d > $annotated"
  bedtools closest -a "$sorted" -b "$GENES" -d > "$annotated"

  echo "   Extracting genes within 1kb (promoter-proximal)"
  # Last column is distance (-d), second-last logic depends on GFF format
  # Use awk to filter distance <=1000, then extract gene name/id
  # For GCF GFF, gene ID in column 9 like ID=gene-XXX;Name=XXX
  awk '$NF <= 1000' "$annotated" | \
    grep -oP 'ID=[^;]+' | sed 's/ID=//' | sort | uniq > "$gene_list" || \
  awk '$NF <= 1000' "$annotated" | cut -f4 | sort | uniq > "$gene_list"

  # Fallback: ensure gene_list has content
  if [[ ! -s "$gene_list" ]]; then
    echo "   (fallback) using cut -f4"
    awk '$NF <= 1000' "$annotated" | cut -f9 | grep -oP 'Name=[^;]+' | sed 's/Name=//' | sort | uniq > "$gene_list"
  fi

  echo "   ✓ $gene_list: $(wc -l < $gene_list) genes"
  head -n 5 "$gene_list" | sed 's/^/      /'
done

echo ""
echo "Annotation complete:"
ls -lh results/*.txt
echo ""
echo "For GO enrichment: upload results/*_gene_list.txt to https://maayanlab.cloud/Enrichr/ (Section 2.7)"
echo "Or run: Rscript scripts/functional_enrichment.R"
echo ""
echo "Verify top targets:"
echo "  grep -i PGA59 results/hos2_annotated.txt | head"
echo "  grep -i NRG1 results/set3_annotated.txt | head"
