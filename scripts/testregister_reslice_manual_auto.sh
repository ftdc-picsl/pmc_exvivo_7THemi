#!/bin/bash

# module load greedy/current
module load ANTs/2.3.4

subj=$1
sess=$2
output_dir=/project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat

# Test goodness of orientation:
rigid_manual=${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reslice_T2w.nii.gz
rigid_automatic=${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reslice_space-MNI_T2w.nii.gz

antsRegistrationSyNQuick.sh -d 3 \
    -f $rigid_automatic \
    -m $rigid_manual \
    -o ${output_dir}/sub-${subj}_ses-${sess}_manual_to_automatic_ \
    -t r

# subjlist=/project/ftdc_volumetric/pmc_exvivo/lists/all_so_far_hemi_20260106.csv
# mkdir -p /project/ftdc_volumetric/pmc_exvivo/logs/testregister_reslice_manual_auto/
# for i in `cat ${subjlist}` ; do     
#     sub=$(echo $i | cut -d ',' -f1)     
#     ses=$(echo $i | cut -d ',' -f2) 
#     bsub -J ${sub} -q bsc_normal -o /project/ftdc_volumetric/pmc_exvivo/logs/testregister_reslice_manual_auto/sub-${sub}_ses-${ses}_%J.txt -n 2 /project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/testregister_reslice_manual_auto.sh $sub $ses
# done