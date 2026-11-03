#!/bin/sh

module unload python
module load miniconda/3-25
eval "$(/appl/miniconda3-25/bin/conda shell.bash hook)"
conda activate  /home/hradhakr/software/pkg/miniconda3/envs/fw_ingest
export PYTHONNOUSERSITE=1
subjlist=$1

for i in `cat ${subjlist}` ; do
  id=$(echo $i | cut -d ',' -f1)
  tp=$(echo $i | cut -d ',' -f2)
  python /project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/move_experimental_acquisitions.py $id $tp
done