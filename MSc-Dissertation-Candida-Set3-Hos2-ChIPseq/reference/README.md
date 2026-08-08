# Reference Genome

Reference used: *Candida albicans* SC5314 Assembly 22
- **Accession:** GCF_000182965.3 ASM18296v3
- **Source:** NCBI Datasets

Download (run inside `reference/`):

```bash
# FASTA
wget https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/182/965/GCF_000182965.3_ASM18296v3/GCF_000182965.3_ASM18296v3_genomic.fna.gz
gunzip GCF_000182965.3_ASM18296v3_genomic.fna.gz

# GFF annotation
wget https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/182/965/GCF_000182965.3_ASM18296v3/GCF_000182965.3_ASM18296v3_genomic.gff.gz
gunzip GCF_000182965.3_ASM18296v3_genomic.gff.gz

# Extract gene features only (for BEDTools closest)
grep -P "\tgene\t" GCF_000182965.3_ASM18296v3_genomic.gff > genes_only.gff
```

Index will be built automatically by `pipeline/03_align.sh` via `bowtie2-build`.

Effective genome size for MACS3: **1.45e7**
