suppressPackageStartupMessages({
  library(optparse)
  library(DESeq2)
  library(readr)
  library(dplyr)
  library(tibble)
})

option_list <- list(
  make_option("--counts", type = "character"),
  make_option("--samples", type = "character"),
  make_option("--contrasts", type = "character"),
  make_option("--outdir", type = "character"),
  make_option("--padj", type = "double", default = 0.05),
  make_option("--log2fc", type = "double", default = 1.0)
)

opt <- parse_args(OptionParser(option_list = option_list))

dir.create(opt$outdir, recursive = TRUE, showWarnings = FALSE)

counts_raw <- read_tsv(opt$counts, show_col_types = FALSE)
samples <- read_tsv(opt$samples, show_col_types = FALSE)
contrasts <- read_tsv(opt$contrasts, show_col_types = FALSE)

count_colnames <- colnames(counts_raw)
sample_cols <- intersect(samples$sample, count_colnames)
if (length(sample_cols) == 0) {
  stop("No sample columns found in count matrix. Check featureCounts output format.")
}

counts_mat <- counts_raw %>%
  dplyr::select(any_of(c("Geneid", "gene_id", "GeneID")), all_of(sample_cols))

gene_col <- colnames(counts_mat)[1]
counts_mat <- counts_mat %>%
  rename(gene_id = all_of(gene_col)) %>%
  column_to_rownames("gene_id")

counts_mat <- as.matrix(counts_mat)
mode(counts_mat) <- "numeric"

coldata <- samples %>%
  dplyr::select(sample, group) %>%
  filter(sample %in% colnames(counts_mat)) %>%
  mutate(group = factor(group))

rownames(coldata) <- coldata$sample
counts_mat <- counts_mat[, coldata$sample, drop = FALSE]

dds <- DESeqDataSetFromMatrix(
  countData = counts_mat,
  colData = coldata,
  design = ~ group
)
dds <- DESeq(dds)

for (i in seq_len(nrow(contrasts))) {
  contrast_name <- contrasts$contrast[i]
  treatment <- contrasts$treatment[i]
  control <- contrasts$control[i]

  res <- results(dds, contrast = c("group", treatment, control))
  res_tbl <- as.data.frame(res) %>%
    rownames_to_column("gene_id") %>%
    as_tibble() %>%
    mutate(
      regulation = case_when(
        padj < opt$padj & log2FoldChange >= opt$log2fc ~ "UP",
        padj < opt$padj & log2FoldChange <= -opt$log2fc ~ "DOWN",
        TRUE ~ "NOT_SIG"
      )
    ) %>%
    arrange(padj)

  out_file <- file.path(opt$outdir, paste0(contrast_name, ".deseq2.tsv"))
  write_tsv(res_tbl, out_file, na = "")
}
