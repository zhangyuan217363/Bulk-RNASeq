# PNAS Release Checklist

Use this checklist before creating the GitHub release linked in manuscript submission.

- [ ] Replace placeholder paths in `config/config.yaml`
- [ ] Verify all sample entries in `metadata/samples.tsv`
- [ ] Confirm contrast definitions in `metadata/contrasts.tsv`
- [ ] Run workflow end-to-end on final dataset
- [ ] Record software environment (`conda env export > envs/rnaseq_env.lock.yml`)
- [ ] Add final accession IDs (GEO/SRA) to `DATA_AVAILABILITY.md`
- [ ] Update `CITATION.cff` repository URL and author names
- [ ] Create a Git tag and GitHub release used in manuscript
