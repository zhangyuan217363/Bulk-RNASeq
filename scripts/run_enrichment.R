suppressPackageStartupMessages({
  library(optparse)
  library(readr)
  library(dplyr)
  library(clusterProfiler)
  library(org.Mm.eg.db)
})

option_list <- list(
  make_option("--deseq", type = "character"),
  make_option("--outdir", type = "character"),
  make_option("--species", type = "character", default = "mmu"),
  make_option("--pvalue", type = "double", default = 0.05),
  make_option("--qvalue", type = "double", default = 0.2)
)

opt <- parse_args(OptionParser(option_list = option_list))

if (opt$species != "mmu") {
  stop("Current script is configured for mmu (org.Mm.eg.db).")
}

deg <- read_tsv(opt$deseq, show_col_types = FALSE) %>%
  mutate(gene_id_clean = sub("\\..*$", "", gene_id))

run_one_set <- function(df, set_name) {
  out_sub <- file.path(opt$outdir, set_name)
  dir.create(out_sub, recursive = TRUE, showWarnings = FALSE)

  if (nrow(df) == 0) {
    write_tsv(tibble(message = "No genes in this set"), file.path(out_sub, "GO_enrich.tsv"))
    write_tsv(tibble(message = "No genes in this set"), file.path(out_sub, "KEGG_enrich.tsv"))
    return(invisible(NULL))
  }

  map_df <- bitr(
    unique(df$gene_id_clean),
    fromType = "ENSEMBL",
    toType = c("ENTREZID", "SYMBOL"),
    OrgDb = org.Mm.eg.db
  )

  if (is.null(map_df) || nrow(map_df) == 0) {
    write_tsv(tibble(message = "ID mapping failed"), file.path(out_sub, "GO_enrich.tsv"))
    write_tsv(tibble(message = "ID mapping failed"), file.path(out_sub, "KEGG_enrich.tsv"))
    return(invisible(NULL))
  }

  entrez <- unique(map_df$ENTREZID)

  ego <- enrichGO(
    gene = entrez,
    OrgDb = org.Mm.eg.db,
    keyType = "ENTREZID",
    ont = "ALL",
    pAdjustMethod = "BH",
    pvalueCutoff = opt$pvalue,
    qvalueCutoff = opt$qvalue,
    readable = TRUE
  )

  ekegg <- enrichKEGG(
    gene = entrez,
    organism = "mmu",
    pvalueCutoff = opt$pvalue,
    qvalueCutoff = opt$qvalue
  )

  go_tbl <- if (!is.null(ego) && nrow(as.data.frame(ego)) > 0) as_tibble(as.data.frame(ego)) else tibble(message = "No GO terms enriched")
  kegg_tbl <- if (!is.null(ekegg) && nrow(as.data.frame(ekegg)) > 0) as_tibble(as.data.frame(ekegg)) else tibble(message = "No KEGG terms enriched")

  write_tsv(go_tbl, file.path(out_sub, "GO_enrich.tsv"), na = "")
  write_tsv(kegg_tbl, file.path(out_sub, "KEGG_enrich.tsv"), na = "")
}

run_one_set(deg, "ALL")
run_one_set(filter(deg, regulation == "UP"), "UP")
run_one_set(filter(deg, regulation == "DOWN"), "DOWN")
