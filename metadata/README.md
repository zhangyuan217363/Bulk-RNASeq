# Metadata Description

`samples.tsv` fields:

- `sample`: unique sample identifier used throughout workflow
- `group`: biological condition/group label
- `fastq_r1`: absolute or relative path to R1 FASTQ
- `fastq_r2`: absolute or relative path to R2 FASTQ

`contrasts.tsv` fields:

- `contrast`: output name for differential analysis result
- `treatment`: treatment group name
- `control`: control group name

Ensure `group` values in `samples.tsv` exactly match `treatment`/`control` labels in `contrasts.tsv`.
