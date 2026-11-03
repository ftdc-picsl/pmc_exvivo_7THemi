#!/bin/bash
module load ANTs/2.3.4

# Base directory
base_dir="/project/ftdc_pipeline/pmc_exvivo/oriented/bids"

# Loop through all matching files
find "$base_dir" -type f -path "*/anat/sub-*_ses-*_acq-300um_T2w_to_MNI_ACPC_space-MNI_0GenericAffine.mat" | while read -r mat_file; do
    # Extract sub and ses labels from the file path
    sub=$(echo "$mat_file" | grep -oP "sub-\w+")
    ses=$(echo "$mat_file" | grep -oP "ses-\w+")

    output_file="${mat_file%.mat}_txt.mat"

    if [ ! -f "$output_file" ]; then
        ConvertTransformFile 3 "$mat_file" "$output_file" --hm --RAS
        echo "Processed: $mat_file -> $output_file"
    fi
done