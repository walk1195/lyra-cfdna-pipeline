#!/bin/bash

############################################################################################
# Run bwa-mem -- ULTIMA CRAM FILES
############################################################################################
echo "Aligning crams to reference genome...."

# Set RG
RG='@RG\tID:'"${SAMPLE}"'\tSM:'"${SAMPLE}"'\tPL:ULTIMA'

# Run bwa 
# -C copies over embedded tags from the fastq header
bwa mem -C ${BWA_DIR} -t ${BWA_THREADS} -R "${RG}" ${FASTQ_DIR}/${SAMPLE}.fastq \
  | samtools sort -@ 1 -T "${TMP_DIR}/${SAMPLE}.sort" -o ${BAM_DIR}/${SAMPLE}.bam

echo "Alignment complete."
