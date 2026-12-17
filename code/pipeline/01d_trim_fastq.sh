#!/bin/bash

############################################################################################
# Run fastq trimming
############################################################################################
echo "Trimming fragments...."

# ==========================================================================================
# Get platform
# ==========================================================================================
PLATFORM=$(echo "${PLATFORM:?PLATFORM not set in config}" | tr '[:upper:]' '[:lower:]')
case "${PLATFORM}" in
    ultima|aviti) ;;
    *) echo "ERROR: PLATFORM must be 'ultima' or 'aviti' (got '${PLATFORM}')" >&2; exit 1 ;;
esac

# ==========================================================================================
# Trim
# ==========================================================================================
# If UG100 samples - Run cutadapt
if [[ "${PLATFORM}" == "ultima" ]]; then
    # Min length filter only (no quality trimming)

    cutadapt -j ${SLURM_CPUS_PER_TASK} \
        -m ${MIN_LEN} \
        -o ${TRIM_DIR}/${SAMPLE}_trimmed.fastq \
        ${FASTQ_DIR}/${SAMPLE}.fastq

    echo "Trimming complete."

# If AVITI24 samples - Run trimmomatic
elif [[ "${PLATFORM}" == "aviti" ]]; then

    # have to specify exact path to .jar wrapper
    java -jar /common/software/install/migrated/trimmomatic/0.33/trimmomatic-0.33.jar SE -threads ${SLURM_CPUS_PER_TASK} \
        ${FASTQ_DIR}/${SAMPLE}.fastq \
        ${TRIM_DIR}/${SAMPLE}_trimmed.fastq \
        LEADING:3 TRAILING:3 SLIDINGWINDOW:4:20 MINLEN:${MIN_LEN}
    
    echo "Trimming complete."

else
    echo "ERROR: Platform must be 'ultima' or 'aviti' (got '${PLATFORM}')" >&2
    exit 1
fi


############################################################################################
# Run fastqc (POST-TRIM)
############################################################################################
echo "Running fastqc on trimmed reads...."

fastqc -t ${SLURM_CPUS_PER_TASK} --extract -o ${FASTQC_TRIM_DIR} ${TRIM_DIR}/${SAMPLE}_trimmed.fastq

echo "fastqc of trimmed samples complete."
