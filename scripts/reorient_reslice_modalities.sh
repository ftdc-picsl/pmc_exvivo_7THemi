#!/bin/bash

subj=$1
sess=$2
T2w_ori=$3
hemi=$4 

# Reorients and reslices all modalities for a given subject and session:
# Reorients T2w images to orientation. Registers them to a manually AC/PC aligned ex vivo subject to AC/PC align them.
# Applies this reorient to the FLASH image (last run, second echo, positive phase encode direction, combined channel).
# Applies this reorient and reslice to the CISS image. 

# T2w- reorient:
/project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/reorient_T2w.sh $subj $sess $T2w_ori

# T2w- reslice:
/project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/reslice_T2w.sh $subj $sess $hemi

# FLASH:
/project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/reorient_FLASH.sh $subj $sess

# CISS:
/project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/reorient_CISS.sh $subj $sess