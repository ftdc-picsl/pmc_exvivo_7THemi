#!/bin/bash

if [[ $# -lt 2 ]] ; then
	echo "USAGE: ./reorient_B0corrected.sh <sub> <ses>"
	exit 1
fi

module unload python
module load python/3.12
subj=$1
sess=$2
t2_bids_orig=/project/ftdc_volumetric/pmc_exvivo/bids/sub-${subj}/ses-${sess}/anat
t2_bids_reorient=/project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat
t2w_orig=${t2_bids_orig}/sub-${subj}_ses-${sess}_acq-300um_T2w.nii.gz

if [ ! -e $t2w_orig ]; then
    echo "Original T2w image not found at ${t2w_orig}. Checking runs..."
    t2w_orig=${t2_bids_orig}/sub-${subj}_ses-${sess}_acq-300um_run-2_T2w.nii.gz
fi
t2w_reorient=${t2_bids_reorient}/sub-${subj}_ses-${sess}_acq-300um_rec-reorient_T2w.nii.gz
if [ ! -e ${t2w_orig} ]; then
    echo "T2w original file $t2w_orig not found for sub-${subj} sess-${sess}. Exiting."
    ls ${t2_bids_orig}
    exit 1
fi
if [ ! -e ${t2w_reorient} ]; then
    echo "T2w reoriented file $t2w_reorient not found for sub-${subj} sess-${sess}. Exiting."
    ls ${t2_bids_reorient}
    exit 1
fi

b0_bids_orig=/project/ftdc_volumetric/pmc_exvivo/B0corrected/sub-${subj}/ses-${sess}/
b0_bids_reorient=/project/ftdc_pipeline/pmc_exvivo/oriented/bids/derivatives/B0corrected/sub-${subj}/ses-${sess}/anat

origB0s=( ${b0_bids_orig}/*nii.gz )
if [[ ! -d $b0_bids_reorient && -z "${my_array[@]}" ]] ; then 
    mkdir -p $b0_bids_reorient
fi
for origB0 in "${origB0s[@]}" ; do 
    reoB0=$( echo $origB0 | sed "s|$b0_bids_orig|$b0_bids_reorient|" )
    reoB0=$( echo $reoB0 | sed "s|part-mag_FLASH_corrected|part-mag_rec-B0correctedreorient_FLASH|" )
    reoFLASH=`ls ${reoB0} 2> /dev/null `
    if [[ ! -e ${reoFLASH} ]]; then
            echo "primary_original ${t2w_orig}"
            echo "primary_reorient ${t2w_reorient} "
            echo "secondary_original ${origB0} "
            echo "output ${reoB0}" 
            python /project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/reorient_secondary_PK.py \
                -primary_original ${t2w_orig} \
                -primary_reorient ${t2w_reorient} \
                -secondary_original ${origB0} \
                -output ${reoB0}
    fi
done
