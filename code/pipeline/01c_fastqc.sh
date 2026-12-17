#!/bin/bash

############################################################################################
# Run fastqc (PRE-TRIM)
############################################################################################
echo "Running fastqc...."

fastqc -t ${SLURM_CPUS_PER_TASK} --extract -o ${FASTQC_DIR} ${FASTQ_DIR}/${SAMPLE}.fastq

echo "fastqc complete."
