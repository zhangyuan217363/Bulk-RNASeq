# Bulk RNA-seq Reproducible Workflow

This repository contains the analysis workflow used for bulk RNA-seq of Pan-B cells isolated from inguinal lymph node.
The pipeline is implemented with Snakemake and includes:

1. Quality control (`fastp`, `FastQC`, `MultiQC`)
2. Alignment (`HISAT2`, `samtools`)
3. Quantification (`featureCounts`)
4. Differential expression (`DESeq2`)
5. Functional enrichment (`clusterProfiler`: GO and KEGG)

## Study-Specific Setup

- Organism: mouse (`mmu`)
- Group comparison: `VLP` vs `Soluble_HA`
- Sample size: 10 (`HA-1` to `HA-5`, `HA-VLP-1` to `HA-VLP-5`)
- DE threshold defaults: `|log2FC| >= 1`, `padj < 0.05`

## Repository Layout

```text
Bulk-RNASeq/
├── README.md
├── LICENSE
├── CODE_AVAILABILITY.md
├── DATA_AVAILABILITY.md
├── CITATION.cff
├── RELEASE_CHECKLIST.md
├── config/
│   ├── config.yaml
│   └── config.example.yaml
├── envs/
│   └── rnaseq_env.yml
├── metadata/
│   ├── contrasts.tsv
│   ├── samples.tsv
│   └── README.md
├── scripts/
│   ├── run_deseq2.R
│   └── run_enrichment.R
├── workflow/
│   └── Snakefile
└── run_pipeline.sh
```

## Runtime Requirements

1. Linux environment
2. Conda (Miniconda or Anaconda)
3. Input assets:
   - raw paired FASTQ files
   - reference genome FASTA
   - reference annotation GTF
   - HISAT2 index files

## Configure Before Running

1. Copy and edit configuration:

```bash
cp config/config.example.yaml config/config.yaml
```

2. Update these fields in `config/config.yaml`:

- `reference.fasta`
- `reference.gtf`
- `reference.hisat2_index_prefix`
- `raw_data_dir`

3. Update FASTQ paths in `metadata/samples.tsv`.

## Run Full Analysis

```bash
bash run_pipeline.sh
```

## Output Structure

Generated outputs are written to `results/`:

- `results/qc/`
- `results/alignment/`
- `results/quantification/`
- `results/differential/`
- `results/enrichment/`

## Reproducibility Notes

- Environment is specified in `envs/rnaseq_env.yml`.
- Pipeline logic is in `workflow/Snakefile`.
- Statistical scripts are in `scripts/`.
- This repository excludes large raw sequencing files and reference resources; see `DATA_AVAILABILITY.md`.

## Suggested Citation

If this workflow is reused, please cite the associated manuscript and link to this repository release/tag used for analysis.

