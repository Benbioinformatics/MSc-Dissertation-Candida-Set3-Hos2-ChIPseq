#!/usr/bin/env Rscript
# functional_enrichment.R — GO enrichment plotting (Section 2.7)
# Upload results/*_gene_list.txt to https://maayanlab.cloud/Enrichr/
# This script provides a local example using clusterProfiler (optional)

# Install if needed:
# BiocManager::install(c("clusterProfiler", "org.Calbicans.db", "enrichplot", "ggplot2"))

library(ggplot2)

# Simple example: read gene lists and plot overlap
set3_genes <- readLines("results/set3_gene_list.txt")
hos2_genes <- readLines("results/hos2_gene_list.txt")

cat(sprintf("Set3 genes: %d\n", length(set3_genes)))
cat(sprintf("Hos2 genes: %d\n", length(hos2_genes)))
cat(sprintf("Shared: %d\n", length(intersect(set3_genes, hos2_genes))))

# Venn-style summary
venn_data <- data.frame(
  set = c("Set3-specific", "Shared", "Hos2-specific"),
  count = c(
    length(setdiff(set3_genes, hos2_genes)),
    length(intersect(set3_genes, hos2_genes)),
    length(setdiff(hos2_genes, set3_genes))
  )
)

p <- ggplot(venn_data, aes(x=set, y=count, fill=set)) +
  geom_col() +
  geom_text(aes(label=count), vjust=-0.5) +
  theme_minimal() +
  labs(title="Comparative Set3 vs Hos2 Targets (promoter-proximal, 1kb)",
       y="Gene count", x="") +
  theme(legend.position="none")

ggsave("results/comparative_targets_barplot.pdf", p, width=6, height=4)
cat("Saved results/comparative_targets_barplot.pdf\n")

# For true GO enrichment, upload to Enrichr manually:
# https://maayanlab.cloud/Enrichr/
# Libraries: GO_Biological_Process_2023, GO_Molecular_Function, GO_Cellular_Component
# Export CSV and place in results/enrichr_*.csv for plotting.
cat("\nFor full GO enrichment, upload gene lists to Enrichr as per Section 2.7\n")
