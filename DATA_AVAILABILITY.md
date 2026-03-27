# Data Availability

This repository does not include raw sequencing files due to size and data management constraints.

The following external inputs are required to run the workflow:

- Raw paired-end FASTQ files for all samples
- Reference genome FASTA
- Gene annotation GTF
- HISAT2 index built from the same reference genome

Sample metadata template is provided in `metadata/samples.tsv`, and comparison definitions are in `metadata/contrasts.tsv`.

For manuscript submission, add the final accession IDs (for example, GEO/SRA) and reference genome build version used in the study.
