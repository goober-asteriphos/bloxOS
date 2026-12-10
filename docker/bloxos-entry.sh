#!/usr/bin/env bash
set -euo pipefail

mkdir -p /storage

# Only provision the baked-in bloxOS disk when the user hasn't mounted custom /boot.* media
if [ ! -e /boot.iso ] && [ ! -e /boot.img ]; then
  if [ ! -f /storage/boot.qcow2 ]; then
    echo "Initializing persistent bloxOS VM disk in /storage/boot.qcow2..."
    cp /opt/bloxos/disk.qcow2 /storage/boot.qcow2
  fi
  ln -sf /storage/boot.qcow2 /boot.qcow2
fi

exec /run/entry.sh "$@"
