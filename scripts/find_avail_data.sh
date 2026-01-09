subjlist=$1
ofile=$2
bids_path=/project/ftdc_pipeline/pmc_exvivo/oriented/bids
echo "Subject,Session,Hemisphere,reorient,reslice-Manual,reslice-auto" > $ofile
for i in `cat ${subjlist}`; do
    sub=$(echo $i | cut -d ',' -f1)
    ses=$(echo $i | cut -d ',' -f2)
    hemi=$(echo $i | cut -d ',' -f3)
    if [ -d /project/ftdc_volumetric/pmc_exvivo/bids/sub-${sub}/ses-${ses}/anat/ ]; then
        if test -n "$(find /project/ftdc_volumetric/pmc_exvivo/bids/sub-${sub}/ses-${ses}/anat/ -maxdepth 1 -type f -name '*_acq-300um_T2w.nii.gz' -print -quit)"; then
            if [ -d ${bids_path}/sub-${sub}/ses-${ses}/anat/ ]; then #find dwi files
                if test -n "$(find ${bids_path}/sub-${sub}/ses-${ses}/anat/ -maxdepth 1 -type f -name '*_rec-reorient_T2w.nii.gz' -print -quit)"; then  
                    reorient=True
                    echo $sub,$ses,$hemi >> /project/ftdc_volumetric/pmc_exvivo/lists/all_so_far_20250625_runpurple.csv
                else
                    reorient=False
                fi
                if test -n "$(find ${bids_path}/sub-${sub}/ses-${ses}/anat/ -maxdepth 1 -type f -name '*_rec-reslice_space-MNI_T2w.nii.gz' -print -quit)"; then  
                    reslice_auto=True
                else
                    reslice_auto=False
                fi
                if test -n "$(find ${bids_path}/sub-${sub}/ses-${ses}/anat/ -maxdepth 1 -type f -name '*_rec-reslice_T2w.nii.gz' -print -quit)"; then  
                    reslice_Manual=True
                else
                    reslice_Manual=False
                fi
            else
                reorient=False
                reslice_auto=False
                reslice_Manual=False
            fi
            echo "sub-${sub},ses-${ses},$hemi,${reorient},${reslice_Manual},${reslice_auto}" >> $ofile
        fi
    fi

done
