#!/bin/bash -l

#SBATCH -N 1
#SBATCH -n 1
#SBATCH -c 64
#SBATCH --job-name=lyra1_pool1_analysis
#SBATCH --partition=msismall
#SBATCH --time=24:00:00
#SBATCH --mem=120g
#SBATCH --tmp=100g # 100g of tmp
#SBATCH --mail-type=BEGIN,END,FAIL
#SBATCH --mail-user=walk1195@umn.edu
#SBATCH --account=modianoj


# Analysis pipeline to process LyRA cfDNA WGS samples.
#
# Pipeline takes in raw .cram files as input and outputs an 'out'
# directory containing subdirectories of results.
#
# Required inputs to run:
#   - Set vars (see below) to reflect current project
#   - Generate samples.txt file in inputs folder
#   - Update GENOME_DIR if necessary
#   - Change name of output and error files

set -euo pipefail

# ==========================================================================================
# Set up bash env
# ==========================================================================================

module load apptainer
module load samtools
module load bwa
module load trimmomatic
module load cutadapt
module load fastqc
module load picard
module load bedtools
module load R/4.4.0-openblas-rocky8
module load java/openjdk-21.0.2

echo $(which bwa)
echo $(which samtools)
echo $(which fastqc)
echo $(which bedtools)
echo $(which R)

# Load config
source config/pipeline_config.sh

# Load picard
export PICARD="java -jar ${PICARD_DIR}/picard.jar"

# Get sample ID
export SAMPLE=$(sed -n "${SLURM_ARRAY_TASK_ID}p" "${SAMPLE_LIST}")
echo "Processing reads for ${PROJ_ID}, ${SAMPLE}...."


# ==========================================================================================
# Execute pipeline
# ==========================================================================================
echo "Processing ${SAMPLE}...."

bash pipeline/01a_cram_to_fastq.sh

# ==========================================================================================
# Merge fastqs -- if libraries were converted from Illumina (e.g. proj132)
# ==========================================================================================
if [[ "${MERGE_FASTQ}" == "T" ]]; then
    echo "Merging FASTQ files for ${SAMPLE}...."
    bash pipeline/01b_merge_fastq.sh
else
    echo "Skipping merge step for ${SAMPLE} (MERGE_FASTQ=${MERGE_FASTQ:-unset})"
fi

# ==========================================================================================
# FASTQC
# ==========================================================================================
bash pipeline/01c_fastqc.sh

# ==========================================================================================
# Trim fastqs
# ==========================================================================================
bash pipeline/01d_trim_fastq.sh

# ==========================================================================================
# Map to genome
# ==========================================================================================

# If UG100 samples
bash pipeline/02a_map_fastq.sh

# If AVITI samples
#bash pipeline/02b_map_aviti.sh

# ==========================================================================================
# Deduplicate -- for PCR-based sequencing only
# ==========================================================================================
bash pipeline/03a_mark_duplicates.sh

# ==========================================================================================
# Run BAM QC
# ==========================================================================================
bash pipeline/03b_collect_qc_metrics.sh

# ==========================================================================================
# Extract fragment lengths
# ==========================================================================================
bash pipeline/04_extract_frag_length.sh

# ==========================================================================================
# Count genomic bin coverage
# ==========================================================================================
bash pipeline/05_count_bins.sh

echo "Finished processing ${SAMPLE}. Results can be found at ${OUT_DIR}"