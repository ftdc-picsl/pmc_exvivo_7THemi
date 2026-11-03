#!/bin/bash

module unload python
module load python/3.12
subj=$1
sess=$2
bids_orig=/project/ftdc_volumetric/pmc_exvivo/bids/sub-${subj}/ses-${sess}/anat
bids_reorient=/project/ftdc_pipeline/pmc_exvivo/oriented/bids/sub-${subj}/ses-${sess}/anat

reoFLASH="/dumb/dumb"
if [[ ! -e ${reoFLASH} ]] ; then
    flash_input_dir=/project/ftdc_volumetric/pmc_exvivo/a_gre/bids_split/sub-${subj}/ses-${sess}/anat/
    if [[ -d ${flash_input_dir} ]] ; then
        run=02
        channel=COMB
        # echo=2
        direction=positive
        
        for part in mag ; do

            echo1_json=${flash_input_dir}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_run-${run}_echo-1_part-${part}_FLASH.json
            if [[ -f $echo1_json ]] ; then 
                echo1_reorient=${bids_reorient}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_run-${run}_echo-1_part-${part}_rec-reorient_FLASH.nii.gz
                echo3_json=${flash_input_dir}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_run-${run}_echo-3_part-${part}_FLASH.json
                echo3_reorient=${bids_reorient}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_run-${run}_echo-3_part-${part}_rec-reorient_FLASH.nii.gz
            
                T2starmap=${bids_reorient}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_run-${run}_part-${part}_rec-reorient_T2starmap.nii.gz
            else 
                echo1_json=${flash_input_dir}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_echo-1_part-${part}_FLASH.json
                if [[ -f $echo1_json ]] ; then 
                    echo1_reorient=${bids_reorient}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_echo-1_part-${part}_rec-reorient_FLASH.nii.gz
                    echo3_json=${flash_input_dir}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_echo-3_part-${part}_FLASH.json
                    echo3_reorient=${bids_reorient}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_echo-3_part-${part}_rec-reorient_FLASH.nii.gz
            
                    T2starmap=${bids_reorient}/sub-${subj}_ses-${sess}_acq-channel${channel}x160um_dir-${direction}_part-${part}_rec-reorient_T2starmap.nii.gz
                fi
            fi
            echo "echo 1: ${echo1_reorient} "
            echo "echo1_json ${echo1_json} "
            echo "echo3_image ${echo3_reorient} "
            echo "echo3_json ${echo3_json}"

            python /project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/t2star_estimator.py \
                -echo1_image ${echo1_reorient} \
                -echo1_json ${echo1_json} \
                -echo3_image ${echo3_reorient} \
                -echo3_json ${echo3_json} \
                -t2star_name ${T2starmap}
            #if [[ ! -e ${bids_reorient}/sub-${subj}_ses-${sess}_acq*160um_*_rec-reorient_FLASH.nii.gz ]]; then
            #    echo "FLASH reoriented file ${flash_reorient} not found for sub-${subj} sess-${sess} part-${part}. Exiting."
            #    ls ${bids_reorient}
            #    exit 1
            #fi
            
        done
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

            #python /project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/reorient_secondary_PK.py \
            #    -primary_original ${t2w_orig} \
            #    -primary_reorient ${t2w_reorient} \
            #    -secondary_original ${flash_orig} \
            #    -output ${flash_reorient}
    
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