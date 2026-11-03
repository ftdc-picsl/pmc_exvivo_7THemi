#!/bin/bash

if [[ $# -lt 2 ]] ; then
	echo "USAGE: ./script.sh <sub> <ses>"
	exit 1
fi

module unload python
module load python/3.12
subj=$1
sess=$2
bids_orig=/project/ftdc_volumetric/pmc_exvivo/bids/sub-${subj}/ses-${sess}/anat
bids_reorient=/project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat
t2w_orig=${bids_orig}/sub-${subj}_ses-${sess}_acq-300um_T2w.nii.gz
if [ ! -e $t2w_orig ]; then
    echo "Original T2w image not found at ${t2w_orig}. Checking runs..."
    t2w_orig=${bids_orig}/sub-${subj}_ses-${sess}_acq-300um_run-2_T2w.nii.gz
fi
t2w_reorient=${bids_reorient}/sub-${subj}_ses-${sess}_acq-300um_rec-reorient_T2w.nii.gz
if [ ! -e ${t2w_orig} ]; then
    echo "T2w original file $t2w_orig not found for sub-${subj} sess-${sess}. Exiting."
    ls ${bids_orig}
    exit 1
fi
if [ ! -e ${t2w_reorient} ]; then
    echo "T2w reoriented file $t2w_reorient not found for sub-${subj} sess-${sess}. Exiting."
    ls ${bids_reorient}
    exit 1
fi
reoFLASH="/just/run/it"
# reoFLASH=`ls ${bids_reorient}/sub-${subj}_ses-${sess}_acq*160um_*_rec-reorient_FLASH.nii.gz 2> /dev/null `
# echo $reoFLASH
if [[ ! -e ${reoFLASH} ]]; then
    flash_input_dir=/project/ftdc_volumetric/pmc_exvivo/a_gre/bids_split/sub-${subj}/ses-${sess}/anat/
    if [ -d ${flash_input_dir} ]; then
        run=02
        channel=COMB
        # echo=2
        direction=positive
        for echo in 1 3; do
        for part in mag ; do
            flash_orig=${flash_input_dir}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_run-${run}_echo-${echo}_part-${part}_FLASH.nii.gz
            flash_reorient=${bids_reorient}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_run-${run}_echo-${echo}_part-${part}_rec-reorient_FLASH.nii.gz
            if [ ! -e ${flash_orig} ]; then
                flash_orig=${flash_input_dir}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_echo-${echo}_part-${part}_FLASH.nii.gz
                flash_reorient=${bids_reorient}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_echo-${echo}_part-${part}_rec-reorient_FLASH.nii.gz
            fi
            echo "primary_original ${t2w_orig}"
            echo "primary_reorient ${t2w_reorient} "
            echo "secondary_original ${flash_orig} "
            echo "output ${flash_reorient}" 
            python /project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/reorient_secondary_PK.py \
                -primary_original ${t2w_orig} \
                -primary_reorient ${t2w_reorient} \
                -secondary_original ${flash_orig} \
                -output ${flash_reorient}
            #if [[ ! -e ${bids_reorient}/sub-${subj}_ses-${sess}_acq*160um_*_rec-reorient_FLASH.nii.gz ]]; then
            #    echo "FLASH reoriented file ${flash_reorient} not found for sub-${subj} sess-${sess} part-${part}. Exiting."
            #    ls ${bids_reorient}
            #    exit 1
            #fi
            
        done; done    
    else
        flash_input_dir=/project/ftdc_volumetric/pmc_exvivo/bids/sub-${subj}/ses-${sess}/anat
        run=3
        # echo=2
        for echo in 1 3; do
            flash_orig=${flash_input_dir}/sub-${subj}_ses-${sess}_acq-160um_echo-${echo}_run-${run}_FLASH.nii.gz
            flash_reorient=${bids_reorient}/sub-${subj}_ses-${sess}_acq-160um_echo-${echo}_run-${run}_rec-reorient_FLASH.nii.gz
            if [ ! -e ${flash_orig} ]; then
                run=2
                flash_orig=${flash_input_dir}/sub-${subj}_ses-${sess}_acq-160um_echo-${echo}_run-${run}_FLASH.nii.gz
                flash_reorient=${bids_reorient}/sub-${subj}_ses-${sess}_acq-160um_echo-${echo}_run-${run}_rec-reorient_FLASH.nii.gz
            fi
            if [ ! -e ${flash_orig} ]; then
                flash_orig=${flash_input_dir}/sub-${subj}_ses-${sess}_acq-160um_echo-${echo}_FLASH.nii.gz
                flash_reorient=${bids_reorient}/sub-${subj}_ses-${sess}_acq-160um_echo-${echo}_rec-reorient_FLASH.nii.gz
            fi
            if [ ! -e ${flash_orig} ]; then
                echo "FLASH original file $flash_orig not found for sub-${subj} sess-${sess}. Exiting."
                ls ${flash_input_dir}
                exit 1
            fi
            
            echo primary_original: ${t2w_orig} 
            echo primary_reorient: ${t2w_reorient} 
            echo secondary_original: ${flash_orig} 
            echo output: ${flash_reorient}

            python /project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/reorient_secondary_PK.py \
                -primary_original ${t2w_orig} \
                -primary_reorient ${t2w_reorient} \
                -secondary_original ${flash_orig} \
                -output ${flash_reorient}
    
        done
    fi
fi

# subjlist=/project/ftdc_volumetric/pmc_exvivo/lists/sheina_dots_leftoverechoes.csv
# mkdir -p /project/ftdc_volumetric/pmc_exvivo/logs/reorient_FLASH_leftoverechoes
# for i in `cat ${subjlist}` ; do
# subj=$(echo $i | cut -d ',' -f1)
# sess=$(echo $i | cut -d ',' -f2)
# # bsub -J ${subj} -q bsc_normal -o /project/ftdc_volumetric/pmc_exvivo/logs/reorient_FLASH_leftoverechoes/sub-${sub}_ses-${ses}_%J.txt -n 1 /project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/reorient_FLASH_leftoverechoes.sh $subj $sess
# /project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/reorient_FLASH_leftoverechoes.sh $subj $sess
# done
