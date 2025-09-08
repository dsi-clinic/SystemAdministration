#!/bin/bash
# Script to run on compute nodes before every job to track and monitor disk space in /mnt
#Set in slurm.conf file:
#Prolog=/etc/slurm/prolog.sh
#PrologFlags=Alloc

DISK_POOL=/mnt/scratch_local/job_images
MOUNT_BASE=/mnt
NODE=$(hostname -s)
JOB_ID=$SLURM_JOB_ID
USER=$SLURM_JOB_USER

# Check if disk exists
if [[ ! -d "/mnt/scratch_local" ]]; then
    echo "[$(date)] Prolog: Disk /mnt/scratch_local not found, skipping."
    exit 0
fi

mkdir -p "$DISK_POOL"

# Get disk requested by this job from GRES
JOB_GRES=$(scontrol show job $JOB_ID | awk -F'=' '/gres=/{print $2}' | tr ',' '\n' | grep '^local:disk:')
SLURM_JOB_GRES_LOCAL_DISK=$(echo "$JOB_GRES" | cut -d: -f3)

# If no disk requested, skip
if [[ -z "$SLURM_JOB_GRES_LOCAL_DISK" || "$SLURM_JOB_GRES_LOCAL_DISK" -le 0 ]]; then
    echo "[$(date)] Prolog: Job $JOB_ID requested no local disk, skipping."
    exit 0
fi

LOOP_IMG="$DISK_POOL/job_${JOB_ID}.img"
MOUNT_DIR="$MOUNT_BASE/job_${JOB_ID}"

mkdir -p "$MOUNT_DIR"

# Create loopback image
dd if=/dev/zero of="$LOOP_IMG" bs=1G count="$SLURM_JOB_GRES_LOCAL_DISK" status=none

# Create filesystem
mkfs.ext4 -F "$LOOP_IMG" >/dev/null 2>&1

# Mount loopback
mount -o loop "$LOOP_IMG" "$MOUNT_DIR"
chown "$USER":"$USER" "$MOUNT_DIR" "$LOOP_IMG"

echo "[$(date)] Prolog: Job $JOB_ID mounted $LOOP_IMG at $MOUNT_DIR ($SLURM_JOB_GRES_LOCAL_DISK GB)"

# Update GRES with available space
TOTAL_FREE=$(df --output=avail -BG "$DISK_POOL" | tail -1 | tr -dc '0-9')
AVAIL_AFTER=$((TOTAL_FREE))
CURRENT_GRES=$(scontrol show node $NODE | awk -F'=' '/Gres=/{print $2}')
CLEANED_GRES=$(echo "$CURRENT_GRES" | sed -E 's/(,?local:disk:[^,]*)//g' | sed 's/^,//;s/,$//')
NEW_GRES="${CLEANED_GRES},local:disk:$AVAIL_AFTER"
scontrol update NodeName=$NODE Gres="$NEW_GRES"

exit 0
