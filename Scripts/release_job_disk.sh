#!/bin/bash
# Script for users to release their own job disk image
# Set as a command
# Usage: release_job_disk <JOB_ID>

DISK_POOL=/mnt/scratch_local/job_images
MOUNT_BASE=/mnt

# Check if JOB_ID is provided
if [[ -z "$1" ]]; then
    echo "Usage: release_job_disk <JOB_ID>"
    exit 1
fi

JOB_ID=$1
USER=$(whoami)

LOOP_IMG="$DISK_POOL/job_${JOB_ID}.img"
MOUNT_DIR="$MOUNT_BASE/job_${JOB_ID}"
FINISH_FILE="$DISK_POOL/job_${JOB_ID}.finish"
FLAG_FILE="$DISK_POOL/job_${JOB_ID}.delete_now"

# Check if finish file exists
if [[ ! -f "$FINISH_FILE" ]]; then
    echo "Finish file not found for JOB $JOB_ID"
    exit 1
fi

# Verify the user owns the job
OWNER=$(stat -c %U "$FINISH_FILE")
if [[ "$OWNER" != "$USER" ]]; then
    echo "You are not the owner of JOB $JOB_ID. Only the job's owner can release it."
    exit 1
fi

# Unmount if mounted
if mountpoint -q "$MOUNT_DIR"; then
    umount "$MOUNT_DIR"
fi

# Remove image and finish file
rm -f "$LOOP_IMG" "$FINISH_FILE"
rm -rf "$MOUNT_DIR"
touch "$FLAG_FILE"

echo "Job $JOB_ID released."