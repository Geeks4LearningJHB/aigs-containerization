#!/usr/bin/env bash
# Restore a tar.gz made by backup-volume.sh into a volume (created if missing).
#   ./scripts/restore-volume.sh backups/regapp_uploads-20261214-101500.tar.gz regapp_uploads
# Stop the containers that use the volume first.
set -euo pipefail
cd "$(dirname "$0")/.."
ARCHIVE=${1:?usage: restore-volume.sh <archive.tar.gz> <volume-name>}
VOL=${2:?usage: restore-volume.sh <archive.tar.gz> <volume-name>}
docker volume create "$VOL" >/dev/null
docker run --rm \
  -v "$VOL":/target \
  -v "$(cd "$(dirname "$ARCHIVE")" && pwd)":/backup:ro \
  alpine:3.20 sh -c "cd /target && tar xzf /backup/$(basename "$ARCHIVE")"
# tar runs as root, so numeric owners (10001, 70, ...) are preserved.
echo "Restored $ARCHIVE into volume $VOL"
