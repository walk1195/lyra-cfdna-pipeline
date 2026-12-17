#!/bin/bash

# TODO: this is old -- merge with 02a_map_fastq.sh, so that it runs this mapping if the samples are aviti

############################################################################################
# Run bwa-mem -- AVITI24 FASTQS
############################################################################################
echo "Aligning fastqs to reference genome...."

# Run bwa
#bwa mem ${BWA_DIR} -t ${SLURM_CPUS_PER_TASK} -R "@RG\tID:${SAMPLE}\tSM:${SAMPLE}\tPL:ULTIMA" ${TRIM_DIR}/${SAMPLE}_trimmed.fastq > ${SAM_DIR}/${SAMPLE}.sam

# Convert sam file to unsorted bam
#samtools view -Sb ${SAM_DIR}/${SAMPLE}.sam > ${SAM_DIR}/unsorted_${SAMPLE}.bam 

# Sort bam files
#samtools sort ${SAM_DIR}/unsorted_${SAMPLE}.bam -o ${BAM_DIR}/${SAMPLE}.bam
RG='@RG\tID:'"${SAMPLE}"'\tSM:'"${SAMPLE}"'\tPL:ULTIMA'

bwa mem ${BWA_DIR} -t ${BWA_THREADS} -R "${RG}" ${TRIM_DIR}/${SAMPLE}_trimmed.fastq | samtools sort -@ 1 -T "${TMP_DIR}/${SAMPLE}.sort" -o ${BAM_DIR}/${SAMPLE}.bam

## Another option would be to use the Ultima Aligner..... but this is based in BWA-mem I think

echo "Alignment complete."
