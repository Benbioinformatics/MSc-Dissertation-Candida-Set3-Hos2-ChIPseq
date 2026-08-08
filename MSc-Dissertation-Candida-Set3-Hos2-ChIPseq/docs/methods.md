# Methods Summary (from Dissertation Section 2)

## 2.1 Dataset Retrieval
- **BioProject PRJNA167841**, yeast-phase only, single-end 30–32bp
- Tools: SRA Toolkit `prefetch` + `fasterq-dump`, gzip

## 2.2 QC
- **FastQC 0.11.9** per sample + **MultiQC 1.18** aggregated
- No trimming (no adapter contamination observed, preserve depth)

## 2.3 Alignment
- **Bowtie2 2.5.2** vs **GCF_000182965.3** (C. albicans SC5314)
- `bowtie2-build` index, then `bowtie2 -x candida_index -U <fastq.gz> -S <sam>` (default)
- SAM→BAM, sort, index via **SAMtools 1.19.2**
- >90% mapping efficiency across replicates (Section 3.2)

## 2.4 Peak Calling
- **MACS3 3.0.4** `callpeak -f BAM -g 1.45e7 -q 0.05 --nomodel --extsize 147`
- 147bp approximates nucleosome DNA length (short reads prevent model building)
- Per-replicate ChIP vs matched Input (Set3 Input SRR503448, Hos2 Input SRR503455)

## 2.5 Signal Tracks
- **deepTools 3.5.4** `bamCoverage --normalizeUsing CPM --binSize 50` → bigWig
- Visualised in **IGV** with MACS peaks

## 2.6 Integration & Annotation
- **BEDTools 2.31** `intersect`: Set3 = 3/3 replicates, Hos2 = 2/2 replicates
- Comparative intersection -> shared (745) vs specific
- `sort -k1,1 -k2,2n` → `bedtools closest -a peaks -b genes_only.gff -d` → promoter filter `awk '$NF<=1000'`

## 2.7 Functional Enrichment
- **Enrichr** (Kuleshov et al. 2016), GO libraries, adjusted p-values
- Lists: `results/set3_gene_list.txt`, `results/hos2_gene_list.txt`

All shell commands in `pipeline/` mirror **Appendix 2**.
