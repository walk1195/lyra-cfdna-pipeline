#!/bin/bash

############################################################################################
# Run ichorCNA to predict copy number alterations in cfDNA
############################################################################################

# ichorCNA Documentation: https://github.com/broadinstitute/ichorCNA/wiki/Usage

# There are 2 main steps in the analysis workflow:

    # (1) Generating read count coverage information using readCounter from the HMMcopy suite.
    # (2) Copy number analysis and prediction of tumor fraction using ichorCNA R package.


# (1) Generate read count coverage

# 1 Mb window, q>20 -- these can be adjusted
software_out/hmmcopy_utils/bin/readCounter --window 1000000 --quality 20 \
--chromosome "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,X,Y" \
/path/to/tumor.bam > /path/to/tumor.wig




# (2) Predict copy number alterations and tumor fraction