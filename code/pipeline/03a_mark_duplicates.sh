
#!/bin/bash

############################################################################################
# Picard MarkDuplicates
############################################################################################
echo "Removing duplicates...."


echo "===== JAVA ENVIRONMENT ====="
module list
which java
java -version
echo "JAVA_HOME: $JAVA_HOME"
echo "PICARD_DIR: $PICARD_DIR"
echo "PICARD: $PICARD"
echo "PATH: $PATH"
echo "============================"


# Run picard
${PICARD} MarkDuplicates \
        I=${BAM_DIR}/${SAMPLE}.bam \
        O=${BAM_DEDUP_DIR}/${SAMPLE}_dedup.bam \
        M=${BAM_DEDUP_DIR}/${SAMPLE}_metrics.txt \
        ASSUME_SORT_ORDER=coordinate \
        REMOVE_DUPLICATES=true \
        CREATE_INDEX=true

echo "Duplicate removal complete."
