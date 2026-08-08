# Comparative Analysis of Genome-wide Chromatin Binding Patterns of Set3 and Hos2 in *Candida albicans* Using ChIP-seq

**Author:** Onwuchekwa Benjamin (E4294137)  
**Programme:** MSc Bioinformatics (with Advanced Practice) — School of Health & Life Sciences, Teesside University  
**Supervisor:** Dr Shweta Kuba  
**Submission:** 06-05-2026  
**BioProject:** [PRJNA167841](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA167841)

> **Reproducible pipeline archived at:** `github.com/Benbioinformatics/MSc-Dissertation-Candida-Set3-Hos2-ChIPseq`

---

## Overview

This repository contains the **fully reproducible bioinformatics pipeline** and final dissertation PDF for a comparative ChIP-seq analysis of the Set3/Hos2 histone deacetylase complex (SET3C) in *Candida albicans* (yeast-phase).

The study re-analysed public SRA data with a modern MACS3 + BEDTools workflow to define high-confidence binding sites:

- **Set3:** 810 reproducible peaks (across 3 replicates)
- **Hos2:** 1,819 reproducible peaks (across 2 replicates)
- **Overlap:** 745 shared regions — substantial but incomplete overlap between scaffolding (Set3) and catalytic (Hos2) subunits.

Promoter-proximal targets are enriched for cytoplasmic translation, macromolecule biosynthesis, and central metabolism (including *TUP1*, *NRG1*, *EFG1*).

**PDF:** `Onwuchekwa_Benjamin_E4294137_Dissertation_Final.docx.pdf` (46 pages)

---

## Repository Structure

```
.
├── Onwuchekwa_Benjamin_E4294137_Dissertation_Final.docx.pdf  # Final dissertation
├── README.md
├── pipeline/                 # Reproducible shell pipeline (see Appendix 2)
│   ├── 00_setup.sh           # Create directories, install checks
│   ├── 01_download.sh        # prefetch + fasterq-dump (SRA Toolkit)
│   ├── 02_qc.sh              # FastQC + MultiQC
│   ├── 03_align.sh           # Bowtie2 indexing & alignment
│   ├── 04_bam_process.sh     # SAM→BAM, sort, index (SAMtools)
│   ├── 05_signal_tracks.sh   # bamCoverage → bigWig (deepTools, CPM)
│   ├── 06_peak_calling.sh    # MACS3 callpeak (q<0.05, --nomodel --extsize 147)
│   ├── 07_reproducible_peaks.sh # BEDTools intersect across replicates
│   ├── 08_annotation.sh      # BEDTools closest + promoter extraction (1kb)
│   └── master_pipeline.sh    # Runs 00→08 in order
├── scripts/
│   ├── functional_enrichment.R # Enrichr / GO plotting example
│   └── visualize_peaks.R       # Peak distribution plots
├── config/
│   └── samples.tsv           # Sample → SRA accession mapping (Table 2.1)
├── env/
│   ├── environment.yml       # Conda env (all tool versions)
│   └── tools_versions.txt    # Exact versions used (Ubuntu 24.04.4 LTS)
├── reference/
│   └── README.md             # How to get GCF_000182965.3 genome + GFF
├── qc/                       # FastQC/MultiQC outputs (generated)
├── results/                  # Annotated gene lists & GO results (generated)
└── docs/
    └── methods.md            # Detailed methods summary
```

---

## Quick Start — Reproduce Entire Analysis

All commands were originally executed on **Ubuntu 24.04.4 LTS**. Tested with conda/mamba.

### 1. Clone & setup

```bash
git clone https://github.com/Benbioinformatics/MSc-Dissertation-Candida-Set3-Hos2-ChIPseq.git
cd MSc-Dissertation-Candida-Set3-Hos2-ChIPseq

# Create environment (contains exact versions from dissertation)
conda env create -f env/environment.yml
conda activate candida-chip

# Or check versions:
cat env/tools_versions.txt
```

### 2. Run the master pipeline

```bash
bash pipeline/master_pipeline.sh
```

This will sequentially:
1. Download 7 SRA runs (PRJNA167841) → `data/*.fastq.gz`
2. QC → `qc/fastqc/` + `qc/multiqc_report.html`
3. Download & index *C. albicans* genome `GCF_000182965.3` → `reference/`
4. Align with Bowtie2 → `aligned/*.bam`
5. Generate CPM-normalized bigWigs → `tracks/*.bw`
6. Call peaks with MACS3 → `peaks/*narrowPeak`
7. Intersect replicates → `peaks/*_common_peaks.bed` + comparative `set3_vs_hos2.bed`
8. Annotate → `results/*_gene_list.txt`

**Estimated runtime:** 2–4 hours (depends on network), **Disk:** ~15 GB
**Peak validation:** Load `tracks/*.bw` + `peaks/*_common_peaks.bed` into [IGV](https://igv.org) as in Section 2.5.

### 3. Functional enrichment (optional)

```r
# In R 4.3
source("scripts/functional_enrichment.R")
# Submits results/set3_gene_list.txt etc. to Enrichr, saves GO plots
```

---

## Sample Table (Table 2.1)

See `config/samples.tsv`:

| Regulator | Sample Type | SRA Accession | Growth |
|-----------|-------------|---------------|--------|
| Set3 | Rep1 | SRR503449 | Yeast |
| Set3 | Rep2 | SRR503450 | Yeast |
| Set3 | Rep3 | SRR503451 | Yeast |
| Set3 | Input | SRR503448 | Yeast |
| Hos2 | Rep1 | SRR503456 | Yeast |
| Hos2 | Rep2 | SRR503457 | Yeast |
| Hos2 | Input | SRR503455 | Yeast |

All single-end 30–32 bp. Analysis limited to yeast-phase to avoid hyphal variability.

---

## Tools & Versions

Exact versions from dissertation (see `env/tools_versions.txt`):

- **OS:** Ubuntu 24.04.4 LTS
- SRA Toolkit 3.0.3 (`prefetch`, `fasterq-dump`)
- FastQC 0.11.9, MultiQC 1.18
- Bowtie2 2.5.2, SAMtools 1.19.2
- deepTools 3.5.4 (`bamCoverage`)
- MACS3 3.0.4 (`callpeak -g 1.45e7 -q 0.05 --nomodel --extsize 147`)
- BEDTools 2.31, R 4.3, IGV, Enrichr

Effective genome size `1.45e7` for *C. albicans*.

---

## Key Results You Should Reproduce

After `07_reproducible_peaks.sh`, check:

```bash
wc -l peaks/set3_common_peaks.bed  # expect 810
wc -l peaks/hos2_common_peaks.bed  # expect 1819
bedtools intersect -a peaks/set3_common_peaks.bed -b peaks/hos2_common_peaks.bed | wc -l # expect 745
```

Top Hos2 targets (Table Appendix 3): *PGA59* (FE 7.77), *ROB1* (6.72), *NRG1* (6.59), *HXK2*, *PMA1*, plus *EFG1*, *TUP1*.

---

## How to Cite

> Onwuchekwa, B. (2026). *Comparative Analysis of Genome-wide Chromatin Binding Patterns of Set3 and Hos2 in Candida albicans Using ChIP-seq.* MSc Dissertation, Teesside University. https://github.com/Benbioinformatics/MSc-Dissertation-Candida-Set3-Hos2-ChIPseq

If re-using pipeline, please cite Hnisz et al. 2012 (original ChIP data) and tool papers (Zhang et al. 2008 for MACS, Langmead & Salzberg 2012 for Bowtie2, etc.).

---

## License & Note

Academic work — contact author before re-use. Code under MIT (see LICENSE). Generative AI declaration in dissertation appendix.

**Questions?** Open an Issue or email E4294137@live.tees.ac.uk
