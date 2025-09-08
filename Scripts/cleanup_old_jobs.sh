#!/bin/bash

# Script to clean up old job loopback images in /mnt/scratch_local/job_images
# set as a cron job every hour or less

DISK_POOL=/mnt/scratch_local/job_images
MOUNT_BASE=/mnt
NODE=$(hostname -s)

# Check if disk exists
if [[ ! -d "$DISK_POOL" ]]; then
    exit 0
fi

#Cleanup 24h finish files
for finish_file in "$DISK_POOL"/job_*.finish; do
    [[ -e "$finish_file" ]] || continue
    JOB_ID=$(basename "$finish_file" .finish | cut -d'_' -f2)
    LOOP_IMG="$DISK_POOL/job_${JOB_ID}.img"
    MOUNT_DIR="$MOUNT_BASE/job_${JOB_ID}"

    CURRENT_TS=$(date +%s)
    JOB_FINISH_TS=$(stat -c %Y "$finish_file")
    SECONDS_PASSED=$((CURRENT_TS - JOB_FINISH_TS))

    # Only delete if 24h passed
    if [[ $SECONDS_PASSED -lt 86400 ]]; then
        echo "[$(date)] Cleanup: Job $JOB_ID finished but 24h not passed yet, keeping mount."
        continue
    fi

    # Unmount if mounted
    if mountpoint -q "$MOUNT_DIR"; then
        umount "$MOUNT_DIR"
    fi

    # Delete image, finish file
    rm -f "$LOOP_IMG" "$finish_file"
    rm -rf "$MOUNT_DIR"

    echo "[$(date)] Cleanup: Job $JOB_ID cleaned up (older than 24h or user-requested)."
done

#Cleanup .delete_now flags without finish files
for flag_file in "$DISK_POOL"/job_*.delete_now; do
    [[ -e "$flag_file" ]] || continue
    JOB_ID=$(basename "$flag_file" .delete_now | cut -d'_' -f2)

    rm -f "$flag_file"

    echo "[$(date)] Cleanup: Job $JOB_ID cleaned up (user-requested via .delete_now)."
done

# Update GRES with available space
AVAIL=$(df --output=avail -BG "$DISK_POOL" | tail -1 | tr -dc '0-9')
CURRENT_GRES=$(scontrol show node $NODE | awk -F'=' '/gres=/{print $2}')
CLEANED_GRES=$(echo "$CURRENT_GRES" | sed -E 's/(,?local:disk:[^,]*)//g' | sed 's/^,//;s/,$//')
NEW_GRES="${CLEANED_GRES},local:disk:$AVAIL"
scontrol update NodeName=$NODE Gres="$NEW_GRES"

echo "[$(date)] Cleanup: GRES updated ($AVAIL GB available)."

exit 0