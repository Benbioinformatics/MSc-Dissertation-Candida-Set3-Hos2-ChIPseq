#!/usr/bin/env Rscript
# visualize_peaks.R — Visualise peak distributions & FE ranking

library(ggplot2)
library(dplyr)

# Read MACS3 narrowPeak: col7 = fold enrichment, col9 = -log10qvalue
# Format: chr start end name score strand signalValue pValue qValue peak
read_narrowPeak <- function(path) {
  df <- read.table(path, header=FALSE)
  colnames(df) <- c("chr","start","end","name","score","strand","signalValue","pValue","qValue","peak")
  df$fe <- df$signalValue
  return(df)
}

# Example: plot Hos2 FE distribution if available
if (file.exists("peaks/hos2_rep1_peaks.narrowPeak")) {
  hos2 <- read_narrowPeak("peaks/hos2_rep1_peaks.narrowPeak")
  p <- ggplot(hos2, aes(x=fe)) +
    geom_histogram(bins=50, fill="steelblue", alpha=0.8) +
    theme_minimal() +
    labs(title="Hos2 peak fold-enrichment distribution (rep1)",
         x="Fold enrichment (MACS3 signalValue)", y="Count")
  ggsave("results/hos2_FE_histogram.pdf", p, width=6, height=4)
  cat("Saved results/hos2_FE_histogram.pdf\n")
}

if (file.exists("peaks/set3_rep1_peaks.narrowPeak") && file.exists("peaks/hos2_rep1_peaks.narrowPeak")) {
  set3 <- read_narrowPeak("peaks/set3_rep1_peaks.narrowPeak")
  cat(sprintf("Set3 rep1: %d peaks, median FE %.2f\n", nrow(set3), median(set3$fe)))
  hos2 <- read_narrowPeak("peaks/hos2_rep1_peaks.narrowPeak")
  cat(sprintf("Hos2 rep1: %d peaks, median FE %.2f\n", nrow(hos2), median(hos2$fe)))
}
