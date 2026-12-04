#!/bin/bash

############################################################################################
# Extracting fragment length
############################################################################################


### If Ultima....

samtools view -F 2308 -q 30 "${BAM_DEDUP_DIR}/${SAMPLE}_dedup.bam" | \
  awk '{c[length($10)]++} END{for(l in c) print l"\t"c[l]}' | \
  sort -n > "${FRAG_LEN_DIR}/${SAMPLE}_frag_lengths.tsv"


# -F 2308 = 4 +256 + 2048
        # 4 = unmapped reads
        # 256 = secondary alignments
        # 2048 = supplementary alignments
# q >= 30 = only keep alignments with mapping quality > 30

# Column 10 grabs the read sequence (SEQ), prints the length

### If Aviti....

# Extract column 9 (TLEN)