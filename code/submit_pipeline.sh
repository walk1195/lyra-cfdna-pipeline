#!/bin/bash

# ================================================================================
# Usage
# ================================================================================

usage() {
    cat <<EOF
Usage: bash submit_pipeline.sh [-s SAMPLE_ID] [-h]

Submits the cfDNA analysis pipeline as a SLURM job array, one task per sample.

Options:
  -s SAMPLE_ID   Run only on a single sample. SAMPLE_ID. Must match a CRAM
                 file in INPUT_DATA_DIR.
                 If not specified (default), runs all samples found in INPUT_DATA_DIR.
  -h             Show this help message and exit.

Notes:
  - Input/output paths and other settings are defined in
    config/pipeline_config.sh (e.g. INPUT_DATA_DIR, LOG_DIR).
  - Existing files in LOG_DIR are deleted on every submission.
  - Array is capped at 10 concurrent tasks at a time.

Examples:
  bash submit_pipeline.sh                  # run all samples
  bash submit_pipeline.sh -s LYRA1_0001_k  # run a single sample
EOF
}

# ================================================================================
# Set up and source scripts
# ================================================================================

# --- Parse args (before any side effects) --- #
SINGLE_SAMPLE=""

while getopts "s:h" opt; do
    case "$opt" in
        s) SINGLE_SAMPLE="$OPTARG" ;;
        h) usage; exit 0 ;;
        *) usage >&2; exit 1 ;;
    esac
done


# --- Config --- #
source config/pipeline_config.sh


# --- Dir setup --- #
bash config/setup_dirs.sh


# --- Make bins file --- #
bash config/make_bins_file.sh


# --- Create symlinks --- #
ln -sf "${INPUT_DATA_DIR}"/*.cram "${RAW_DIR}"/


# ================================================================================
# Generate sample list

# Derive sample IDs from CRAM filenames, supporting both naming conventions:

#  (1) proj132 (Illumina-converted, 2 files per sample):
#       LYRA1_0001_k-AGAGTATCAG-GGATACAGGT.cram  -> LYRA1_0001_k
#       LYRA1_0001_k-NA-GGATACAGGT.cram          -> LYRA1_0001_k

#  (2) proj0145 (native Ultima + Illumina stubby adapter, 1 file per sample):
#       449568-LYRA1_0002_k_p3b2-Z0011-CACGCACTGCCAGAT.cram -> LYRA1_0002_k_p3b2

# ================================================================================

ALL_SAMPLES=$(
    find "${INPUT_DATA_DIR}" -maxdepth 1 -name "*.cram" -printf '%f\n' \
        | sed -E \
            -e 's/^[0-9]+-(.+)-Z[0-9]+-[ACGT]+\.cram$/\1/' \
            -e 's/-([ACGT]+|NA)-[ACGT]+\.cram$//' \
        | sort -u
)

if [[ -z "${ALL_SAMPLES}" ]]; then
    echo "ERROR: no samples found in ${INPUT_DATA_DIR}" >&2
    exit 1
fi

# Grab single test sample (after checking it exists), or grab all samples
if [[ -n "${SINGLE_SAMPLE}" ]]; then
    if ! grep -Fxq -- "${SINGLE_SAMPLE}" <<< "${ALL_SAMPLES}"; then
        echo "ERROR: Sample ${SINGLE_SAMPLE} not found in ${INPUT_DATA_DIR}" >&2
        exit 1
    fi
    echo "${SINGLE_SAMPLE}" > "${SAMPLE_LIST}"
else
    echo "${ALL_SAMPLES}" > "${SAMPLE_LIST}"
fi

# Grab N
N=$(wc -l < "${SAMPLE_LIST}")

# ================================================================================
# Prepare logs dir
# ================================================================================

echo "Clearing old logs in ${LOG_DIR}..."
rm -f "${LOG_DIR:?}"/*

# ================================================================================
# Submit main job array
# ================================================================================
echo "Submitting cfDNA analysis pipeline as SLURM job array (${N} samples)..."

# Call per-sample pipeline
ARRAY_JOB_ID=$(sbatch --parsable \
    --array=1-"${N}"%20 \
    --output="${LOG_DIR}/%A_%a.out" \
    --error="${LOG_DIR}/%A_%a.err" \
    run_pipeline.sh)
ARRAY_JOB_ID="${ARRAY_JOB_ID%%;*}"   # strips a ";cluster" suffix on multi-cluster setups

# ================================================================================
# Submit summary job array
# ================================================================================
# echo "Submitted array job ${ARRAY_JOB_ID}; summary will run after it finishes."
# Call summary script
# sbatch \
#     --dependency=afterok:"${ARRAY_JOB_ID}" \
#     --kill-on-invalid-dep=yes \
#     --job-name=lyra1_summary \
#     --output="${LOG_DIR}/%x_%j.out" \
#     --error="${LOG_DIR}/%x_%j.err" \
#     run_summary.sh