#!/usr/bin/env bash
set -euo pipefail

mount_point="$HOME/nas"

if findmnt -rn --mountpoint "$mount_point" >/dev/null 2>&1; then
    sudo -v
    timeout -k 2 5 sudo umount "$mount_point" 2>/dev/null || sudo umount -l "$mount_point"
    echo "Unmounted $mount_point"
    exit 0
fi
