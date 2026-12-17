#!/bin/bash

############################################################################################
# Extracting fragment length
############################################################################################

echo "Extracting fragment lengths for short samples..."

### IF ULTIMA.....

samtools view -F 2308 -q 30 "${BAM_DEDUP_DIR}/${SAMPLE}_dedup.bam" | \
  awk '{c[length($10)]++} END{for(l in c) print l"\t"c[l]}' | \
  sort -n > "${FRAG_LEN_DIR}/${SAMPLE}_frag_lengths.tsv"

echo "Fragment length quantification complete."

# -F 2308 = 4 +256 + 2048
        # 4 = unmapped reads
        # 256 = secondary alignments
        # 2048 = supplementary alignments
# q >= 30 = only keep alignments with mapping quality > 30

# Column 10 grabs the read sequence (SEQ), prints the length

### IF AVITI......

# Restrict aviti insert sizes to <295 bp (TLEN scores, column 9) - or whatever the UG100 adapter overlap threshold allows (300-min_adapter_overlap)

# Also match the min threshold (50 or 80 bp)

# Process the same:
		
		# Adapter trimming: Use fastp or cutadapt in paired-end mode (--detect_adapter_for_pe in fastp) so reads shorter than the AVITI read cycle length (e.g., 2x150 bp) have read-through adapters cleanly stripped prior to mapping.

		# align

		# extract properly paired reads, remove unmapped reads, secondary alignments, duplicates, low qual reads

		# extract abs of TLEN



		##### COMPARISON

		# normalize histogram bin counts by total # filtered fragments within the min,max window

		# Calculate ratios of 100-150, vs 151-220 bp

		# Check for modal peak position (166-167) 