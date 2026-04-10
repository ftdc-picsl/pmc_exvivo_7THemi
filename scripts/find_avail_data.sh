#!/bin/sh

subjlist=$1
ofile=$2
bids_path=/project/ftdc_pipeline/pmc_exvivo/oriented/bids
echo "Subject,Session,Hemisphere,T2w_reorient,T2w_reslice-Manual,T2w_reslice-auto,FLASH_OG,FLASH_agre,FLASH_reorient,DOTS,PURPLE" > $ofile
for i in `cat ${subjlist}`; do
    sub=$(echo $i | cut -d ',' -f1)
    ses=$(echo $i | cut -d ',' -f2)
    hemi=$(echo $i | cut -d ',' -f3)
    if [ -d /project/ftdc_volumetric/pmc_exvivo/bids/sub-${sub}/ses-${ses}/anat/ ]; then
        if test -n "$(find /project/ftdc_volumetric/pmc_exvivo/bids/sub-${sub}/ses-${ses}/anat/ -maxdepth 1 -type f -name '*_acq-300um_T2w.nii.gz' -print -quit)"; then
            if test -n "$(find /project/ftdc_volumetric/pmc_exvivo/bids/sub-${sub}/ses-${ses}/anat/ -maxdepth 1 -type f -name '*acq-160um*FLASH*' -print -quit)"; then  
                flash_og=True
            else
                flash_og=False
            fi
            if [ -d /project/ftdc_volumetric/pmc_exvivo/a_gre/bids_split/sub-${sub}/ses-${ses}/anat/ ]; then
                if test -n "$(find /project/ftdc_volumetric/pmc_exvivo/a_gre/bids_split/sub-${sub}/ses-${ses}/anat/ -maxdepth 1 -type f -name '*_acq-channelCOMBx160um_dir-positive*echo-3_part-phase_FLASH.nii.gz' -print -quit)"; then  
                    flash_agre=True
                else
                    flash_agre=False
                fi
            else
                flash_agre=False
            fi 
            if [ -d ${bids_path}/sub-${sub}/ses-${ses}/anat/ ]; then #find dwi files
                if test -n "$(find ${bids_path}/sub-${sub}/ses-${ses}/anat/ -maxdepth 1 -type f -name '*_rec-reorient_T2w.nii.gz' -print -quit)"; then  
                    T2w_reorient=True
                    # echo $sub,$ses,$hemi >> /project/ftdc_volumetric/pmc_exvivo/lists/all_so_far_20250625_runpurple.csv
                else
                    T2w_reorient=False
                fi
                if test -n "$(find ${bids_path}/sub-${sub}/ses-${ses}/anat/ -maxdepth 1 -type f -name '*_rec-reslice_space-MNI_T2w.nii.gz' -print -quit)"; then  
                    T2w_reslice_auto=True
                else
                    T2w_reslice_auto=False
                fi
                if test -n "$(find ${bids_path}/sub-${sub}/ses-${ses}/anat/ -maxdepth 1 -type f -name '*_rec-reslice_T2w.nii.gz' -print -quit)"; then  
                    T2w_reslice_Manual=True
                else
                    T2w_reslice_Manual=False
                fi
                if test -n "$(find ${bids_path}/sub-${sub}/ses-${ses}/anat/ -maxdepth 1 -type f -name '*_acq*160um_*_rec-reorient_FLASH*' -print -quit)"; then  
                    flash_reorient=True
                else
                    flash_reorient=False
                fi
                if test -n "$(find ${bids_path}/sub-${sub}/ses-${ses}/anat/ -maxdepth 1 -type f -name '*_cortexdots_final*' -print -quit)"; then  
                    dots=True
                else
                    dots=False
                fi
                if [ -e /project/ftdc_pipeline/pmc_exvivo/oriented/purple_v1.4.2/exvivo_t2w/sub-${sub}/ses-${ses}/data_for_inference/output_from_nnunet_inference/sub-${sub}_ses-${ses}_acq-300um_rec-reorient_T2w.nii.gz ]; then
                    purple=True
                else
                    purple=False
                fi
            else
                T2w_reorient=False
                T2w_reslice_auto=False
                T2w_reslice_Manual=False
                flash_reorient=False
                dots=False
                purple=False
            fi
            echo "${sub},${ses},$hemi,${T2w_reorient},${T2w_reslice_Manual},${T2w_reslice_auto},${flash_og},${flash_agre},${flash_reorient},${dots},${purple}" >> $ofile
        fi
    fi

done
