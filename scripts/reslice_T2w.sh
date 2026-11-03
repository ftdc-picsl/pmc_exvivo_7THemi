#!/bin/bash

# module load greedy/current
module load ANTs/2.3.4

subj=$1
sess=$2
hemi=$3
hemi=${hemi,,}  # convert to lowercase
output_dir=/project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat
mkdir -p $output_dir
template=/project/ftdc_volumetric/pmc_exvivo/template/tpl-MNI152NLin6Asym_res-300um_desc-brain_hemi-${hemi}_T1w.nii.gz

if [ ! -e ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reslice_space-MNI_T2w.nii.gz ]; then
echo "Registering T2w to hemisphere template"
antsRegistrationSyNQuick.sh -d 3 \
    -f $template \
    -m ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reorient_T2w.nii.gz \
    -o ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_T2w_to_MNI_ACPC_space-MNI_ \
    -t r

mv ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_T2w_to_MNI_ACPC_space-MNI_Warped.nii.gz ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reslice_space-MNI_T2w.nii.gz
else
    echo "Resliced T2w image already exists for sub-${subj} ses-${sess} in ${output_dir}"
fi


module load ANTs/2.3.4
mat_file="${output_dir}/sub-${subj}_ses-${sess}_acq-300um_T2w_to_MNI_ACPC_space-MNI_0GenericAffine.mat"
output_file="${output_dir}/sub-${subj}_ses-${sess}_acq-300um_T2w_to_MNI_ACPC_space-MNI_0GenericAffine_txt.mat"
ConvertTransformFile 3 "$mat_file" "$output_file" --hm --RAS

# echo "Applying transform to reslice T2w image"
# antsApplyTransforms -d 3 \
#     -i ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reorient_T2w.nii.gz \
#     -r $template \
#     -o ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reslice_space-MNI_T2w.nii.gz \
#     -t ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_T2w_to_hemileft_ACPC_space-MNI_0GenericAffine.mat \
#     -n Linear

# greedy \
#   -d 3 \
#   -a \
#   -dof 6 \
#   -m NCC 2x2x2 \
#   -i ${template} ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reorient_T2w.nii.gz \
#   -o ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reorienttoACPC_T2w.mat \
#   -ia-image-centers


# # reslice
# greedy -d 3 -rf $template -ri LINEAR \
#        -rm ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reorient_T2w.nii.gz ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reslice_T2w.nii.gz \
#        -r ${output_dir}/sub-${subj}_ses-${sess}_acq-300um_rec-reorienttoACPC_T2w.mat



# mkdir -p /project/ftdc_volumetric/pmc_exvivo/logs/reslice_T2w/
# subjlist=/project/ftdc_volumetric/pmc_exvivo/lists/all_so_far_hemi_20260106.csv
# for i in `cat ${subjlist}` ; do
#     sub=$(echo $i | cut -d ',' -f1)
#     ses=$(echo $i | cut -d ',' -f2)
#     hemi=$(echo $i | cut -d ',' -f3)
# # bsub -J ${sub} -q bsc_normal -o /project/ftdc_volumetric/pmc_exvivo/logs/reslice_T2w/sub-${sub}_ses-${ses}_%J.txt -n 2 /project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/reslice_T2w.sh $sub $ses $hemi
# /project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/reslice_T2w.sh $sub $ses $hemi

# done