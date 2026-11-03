#!/bin/bash

subjlist=/project/ftdc_volumetric/pmc_exvivo/scripts/transfer_lambda_commands_missing_reslice_mat.csv
for i in `cat ${subjlist}` ; do
    subj=$(echo $i | cut -d ',' -f1)
    sess=$(echo $i | cut -d ',' -f2)
    echo "#!/bin/bash" > /project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat/making_of_rec-reslice_T2w_transform_matrix.sh

    echo module load ANTs/2.3.4 >> /project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat/making_of_rec-reslice_T2w_transform_matrix.sh

    echo echo "Recreating the reslice transform since it was somehow lost for sub-${subj}/ses-${sess}..." >> /project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat/making_of_rec-reslice_T2w_transform_matrix.sh
    echo antsRegistrationSyNQuick.sh -d 3 -f /project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat/sub-${subj}_ses-${sess}_acq-300um_rec-reslice_T2w.nii.gz -m /project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat/sub-${subj}_ses-${sess}_acq-300um_rec-reorient_T2w.nii.gz -o /project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat/sub-${subj}_ses-${sess}_acq-300um_fixed-reslice_moving-reorient_ -t r >> /project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat/making_of_rec-reslice_T2w_transform_matrix.sh
    echo ConvertTransformFile 3 /project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat/sub-${subj}_ses-${sess}_acq-300um_fixed-reslice_moving-reorient_0GenericAffine.mat /project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat/sub-${subj}_ses-${sess}_acq-300um_rec-reslice_T2w.mat --hm --RAS >> /project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat/making_of_rec-reslice_T2w_transform_matrix.sh
    chmod a+rwx /project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat/making_of_rec-reslice_T2w_transform_matrix.sh
    echo "Created script for sub-${subj}/ses-${sess} to recreate the reslice transform matrix."
    /project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat/making_of_rec-reslice_T2w_transform_matrix.sh
    touch /project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat/NOTE_sub-${subj}_ses-${sess}_acq-300um_rec-reslice_T2w.mat_WAS_MADE_RETROSPECTIVELY
done