#!/bin/bash

set -euo pipefail

# Refer to the README to create a json file with the trimming formats (for ex. look at the **Example Formats** section).

# To use the formats file from outside the container, a volume containing the file must be mounted and the `-i` flag passed to the docker client.<br>
# This command mounts the local directory `formats` at `/mnt/formats` in the container.

# ```
# $ docker run --rm -v ./formats:/mnt/formats -i trimmer trimmer --desc /mnt/formats/formats.json --format "no trimming" < input.sam > out.sam
# ```

# To mount a data local directory and operate on input and output files located in it as the current user

# ```
# $ docker run --rm -v ./formats:/mnt/formats -v ./data:/data --user $(id -u):$(id -g) trimmer trimmer --desc /mnt/formats/formats.json --format "no trimming" --input /data/input.sam --output /data/out.sam
# ```

# To work inside the container with mounted directories

# ```
# $ docker run -it --rm -v ./formats:/mnt/formats -v ./data:/data --user $(id -u):$(id -g) trimmer bash

# # trimmer --version
# trimmer: 5.2.0 2f06933+ 2024-02-07 14:39:18+0000

# # trimmer --desc /trimmer/formats/formats.json --format "no trimming" --input /data/input.sam --output /data/out.sam
# ```


# Ensure samtools is loaded if converting CRAM to SAM on the fly
module load samtools

apptainer exec ${TRIMMER_SIF} trimmer --desc format.json \
--nthreads 60 \
--progress \
 --cram true \
 --input input.cram \
 --output output.cram

# where ${TRIMMER_SIF} = /projects/standard/modianoj/shared/containers/trimmer.sif


samtools view -h "$INPUT_CRAM" | \
  apptainer exec "$TRIMMER_SIF" trimmer \
  --desc "$FORMAT_JSON" \
  --format "$FORMAT_NAME" \
  --output "$OUTPUT_SAM"



### Ultima trimmer tool ###

# Bind your data and formats directories
apptainer exec -B /scratch.global/$USER:/data \
  trimmer.sif trimmer \
  --desc /data/formats/formats.json \
  --format "<YOUR_FORMAT_NAME>" \
  --input /data/input.sam \
  --output /data/trimmed_output.sam


To read and write CRAM externally using pipes:

```
$ samtools view -h -T reference.fasta input.cram \
| trimmer --desc format.json \
| samtools view - -C  -o output.cram
```

or to read CRAM natively:

```
$ trimmer --desc format.json --input input.cram --reference reference.fasta \
| samtools view - -C -T <reference.fasta> -o output.cram
```

or to write CRAM natively:

```
$ samtools view -h -T reference.fasta input.cram \
| trimmer --desc format.json --cram true --output output.cram
```
