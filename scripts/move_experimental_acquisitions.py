#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
HR April 2026

This script is used to move the experimental 500um FLASH scans and rotated 160um scans from the pmc_exvivo project to the pmc_exvivo_experimental project in Flywheel. The script will look for acquisitions that match the specified regex patterns and move them to the destination project while preserving the subject and session structure.

This script should be run after the rename_flywheel_sessions.py script to ensure that the subject and session labels are standardized.

To then run the remaining curation steps, the output csv file from the rename_flywheel_sessions.py script can be used to identify which sessions have been moved and need to be curated, and the curation steps can be run on those sessions in the pmc_exvivo_experimental project. Use run_preproc_pipeline.sh in /project/ftdc_volumetric/pmc_exvivo_experimental/scripts/ex_vivo_preproc/scripts/ to do everything else.
 
******************************************************************
Environment setup:
module unload python
module load miniconda/3-25
eval "$(/appl/miniconda3-25/bin/conda shell.bash hook)"
conda activate  /home/hradhakr/software/pkg/miniconda3/envs/fw_ingest
export PYTHONNOUSERSITE=1
******************************************************************
"""

import flywheel
import argparse
import re
import logging
from typing import List
from flywheel import BulkApi

SOURCE_GROUP_ID = "cfn"
SOURCE_PROJECT_LABEL = "pmc_exvivo"

DEST_GROUP_ID = "pennftdcenter"
DEST_PROJECT_LABEL = "pmc_exvivo_experimental"

# Regex patterns (case-insensitive)
TARGET_PATTERNS = [
    r"a_gre_exvivo_500um.*",
    r".*rotate.*",
]
DRY_RUN = False  


logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s"
)

def compile_patterns(patterns: List[str]):
    compiled = []
    for p in patterns:
        try:
            compiled.append(re.compile(p, re.IGNORECASE))
        except re.error as e:
            raise ValueError(f"Invalid regex '{p}': {e}")
    return compiled

def matches_series(acq, compiled_patterns):
    candidates = [
        getattr(acq, "series_description", ""),
        getattr(acq, "label", ""),
        getattr(acq, "uid", "")
    ]
    if hasattr(acq, "info") and isinstance(acq.info, dict):
        candidates.extend([
            acq.info.get("SeriesDescription", ""),
            acq.info.get("ProtocolName", "")
        ])
    for value in candidates:
        for pattern in compiled_patterns:
            if pattern.search(str(value)):
                return True
    return False

def get_series_description(acq):
    """Get robust series description for logging."""
    if hasattr(acq, "series_description") and acq.series_description:
        return acq.series_description
    if hasattr(acq, "info") and isinstance(acq.info, dict):
        return acq.info.get("SeriesDescription") or acq.info.get("ProtocolName") or "NA"
    return "NA"

def get_or_create_subject(project, label):
    for s in project.subjects():
        if s.label == label:
            return s
    logging.info(f"Creating subject: {label}")
    return project.add_subject(label=label)

def get_or_create_session(subject, label):
    for s in subject.sessions():
        if s.label == label:
            return s
    logging.info(f"Creating session: {label}")
    return subject.add_session(label=label)

def already_in_destination(acq, dest_project_id, fw):
    try:
        session = fw.get(acq.parents.session)
        subject = fw.get(session.parents.subject)
        project = fw.get(subject.parents.project)
        return project.id == dest_project_id
    except Exception:
        return False

def main(subject_label, session_label):
    fw = flywheel.Client()
    print(type(fw))
    compiled_patterns = compile_patterns(TARGET_PATTERNS)

    src_group = fw.get(SOURCE_GROUP_ID)
    src_project = next((p for p in src_group.projects() if p.label == SOURCE_PROJECT_LABEL), None)
    if not src_project:
        logging.error(f"Source project '{SOURCE_PROJECT_LABEL}' not found in group '{SOURCE_GROUP_ID}'")
        return

    dest_group = fw.get(DEST_GROUP_ID)
    dest_project = next((p for p in dest_group.projects() if p.label == DEST_PROJECT_LABEL), None)
    if not dest_project:
        logging.error(f"Destination project '{DEST_PROJECT_LABEL}' not found in group '{DEST_GROUP_ID}'")
        return

    subject = next((s for s in src_project.subjects() if s.label == subject_label), None)
    if not subject:
        logging.error(f"Subject '{subject_label}' not found in source project")
        return

    session = next((s for s in subject.sessions() if s.label == session_label), None)
    if not session:
        logging.error(f"Session '{session_label}' not found")
        return

    acquisitions = session.acquisitions()
    matches = [
        acq for acq in acquisitions
        if matches_series(acq, compiled_patterns)
        and not already_in_destination(acq, dest_project.id, fw)
    ]

    if not matches:
        logging.info("no experimental scans found")
        return

    logging.info(f"{len(matches)} matching acquisitions found")

    # ---- Ensure destination subject/session ----
    dest_subject = get_or_create_subject(dest_project, subject_label)
    dest_session = get_or_create_session(dest_subject, session_label)



    # ---- Move acquisitions ----
    for acq in matches:
        series_desc = get_series_description(acq)
        logging.info(f"Moving: {acq.label} | series={series_desc}")
        if not DRY_RUN:
            try:
                real_acq = fw.get(acq.id)
                real_acq.update({"session": dest_session.id})
                # real_acq = Acquisition(fw.api_client, acq.to_dict())
                # print(type(real_acq))
                # print(hasattr(real_acq, "move"))
                # real_acq.move(dest_session.id)
                # fw.api.patch(f"/acquisitions/{acq.id}", json={"session": dest_session.id})

            except Exception as e:
                logging.error(f"Failed to move {acq.id}: {e}")

    logging.info("Completed.")


# Initialize the API client


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("subject", help="Subject label")
    parser.add_argument("session", help="Session label")
    args = parser.parse_args()
    main(args.subject, args.session)