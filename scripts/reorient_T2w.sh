#!/bin/bash
# Usage: ./reorient_reslice_T2w.sh $subj $sess

module load afni_openmp
module load ANTs/2.3.4
module load mrtrix3/3.0.1

# Check with Pulkit for T2w volumetric template

subj=$1
sess=$2
orientation=$3

orig_T2w=/project/ftdc_volumetric/pmc_exvivo/bids/sub-${subj}/ses-${sess}/anat/sub-${subj}_ses-${sess}_acq-300um_T2w.nii.gz

if [ ! -e $orig_T2w ]; then
    echo "Original T2w image not found at ${orig_T2w}. Checking runs..."
    orig_T2w=/project/ftdc_volumetric/pmc_exvivo/bids/sub-${subj}/ses-${sess}/anat/sub-${subj}_ses-${sess}_acq-300um_run-2_T2w.nii.gz
fi

output_dir=/project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat
# rm -rf $output_dir
mkdir -p $output_dir
echo "Copying original T2w to ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reorient_T2w.nii.gz"
cp $orig_T2w ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reorient_T2w.nii.gz
echo "Reorienting ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reorient_T2w.nii.gz to $orientation"
3drefit -orient $orientation ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reorient_T2w.nii.gz
