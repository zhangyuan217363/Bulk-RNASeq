#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "${PROJECT_DIR}"

if ! command -v conda >/dev/null 2>&1; then
  echo "ERROR: conda not found. Please install Miniconda/Anaconda first."
  exit 1
fi

ENV_NAME="rnaseq_pnas"
if ! conda env list | awk '{print $1}' | grep -q "^${ENV_NAME}$"; then
  echo "[INFO] Creating conda environment: ${ENV_NAME}"
  conda env create -f envs/rnaseq_env.yml
fi

eval "$(conda shell.bash hook)"
conda activate "${ENV_NAME}"

snakemake \
  --snakefile workflow/Snakefile \
  --cores 16 \
  --printshellcmds \
  --rerun-incomplete

echo "[INFO] Pipeline finished. Results are under results/."
