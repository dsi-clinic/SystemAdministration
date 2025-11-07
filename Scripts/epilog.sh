#!/bin/bash

#Script to run on compute nodes after every job to track and monitor the disk space in /mnt
#set in slurm.conf file:
#Epilog=/etc/slurm/epilog.sh
DISK_POOL=/mnt/scratch_local/job_images
NODE=$(hostname -s)
JOB_ID=$SLURM_JOB_ID

# Check if disk exists
if [[ ! -d "/mnt/scratch_local" ]]; then
    echo "[$(date)] Epilog: Disk /mnt/scratch_local not found, skipping."
    exit 0
fi

# Get disk requested by this job from GRES
JOB_GRES=$(scontrol show job $JOB_ID | awk -F'=' '/gres=/{print $2}' | tr ',' '\n' | grep '^local:disk:')
SLURM_JOB_GRES_LOCAL_DISK=$(echo "$JOB_GRES" | cut -d: -f3)

# Exit if no disk requested
if [[ -z "$SLURM_JOB_GRES_LOCAL_DISK" || "$SLURM_JOB_GRES_LOCAL_DISK" -le 0 ]]; then
    echo "[$(date)] Epilog: Job $JOB_ID did not request local disk, skipping."
    exit 0
fi

# Record finish timestamp for this job
FINISH_FILE="$DISK_POOL/job_${JOB_ID}.finish"
touch "$FINISH_FILE"


exit 0
