# Code Availability

All analysis code for the bulk RNA-seq workflow is provided in this repository.

- Workflow engine: `workflow/Snakefile`
- Differential expression script: `scripts/run_deseq2.R`
- Enrichment script: `scripts/run_enrichment.R`
- Runtime environment: `envs/rnaseq_env.yml`
- Entry point: `run_pipeline.sh`

To ensure reproducibility for manuscript review, archive a tagged release on GitHub and cite that release in the manuscript code availability statement.
