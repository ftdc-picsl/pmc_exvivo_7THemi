#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
HR September 2026

Our dcm2niix conversion of the a_gre acquisitions in the pmc_exvivo project is incorrect, resulting in FLASH nifti files that are not usable.
This script is used to delete the incorrectly converted FLASH nifti files (newer a_gre acquisitions only) to prevent confusion
******************************************************************
Environment setup:
module unload python
module load miniconda/3-25
eval "$(/appl/miniconda3-25/bin/conda shell.bash hook)"
conda activate  /home/hradhakr/software/pkg/miniconda3/envs/fw_ingest
export PYTHONNOUSERSITE=1
python /project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/fw_delete_incorrect_FLASH_niftis.py
******************************************************************
"""

import flywheel
import argparse
import re
import logging
from typing import List
from flywheel import BulkApi

group_name = "cfn"
project_name = "pmc_exvivo"

fw = flywheel.Client()
group = fw.get(group_name)
project = fw.projects.find_first(f'label="{project_name}"')

if not project:
    raise ValueError(f"Project '{PROJECT_LABEL}' not found.")

print(f"Connected to project: {project.label} ({project.id})")


FILENAME_PATTERN = re.compile(r'(a_gre*)', re.IGNORECASE)

deleted_count = 0

for session in project.sessions():
    for acq in session.acquisitions():
        acq = fw.get_acquisition(acq.id)
        
        if not acq.files:
            continue
            
        for file_obj in acq.files:
            # Must be a NIfTI file
            if file_obj.type == 'nifti' and FILENAME_PATTERN.search(file_obj.name):
                
                    print(f"Match found in acquisition: {acq.label}")
                    
                    try:
                        acq.delete_file(file_obj.name)                        
                        print(f"Successfully deleted: {file_obj.name}")
                        deleted_count += 1
                    except Exception as e:
                        print(f"Error deleting file {file_obj.name}: {e}")

print(f"\nExecution finished. Total files targeted/deleted: {deleted_count}")


