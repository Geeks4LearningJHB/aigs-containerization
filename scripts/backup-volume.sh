#!/usr/bin/env bash
# File-level backup of ANY volume into a tar.gz, using a throwaway Alpine container.
#   ./scripts/backup-volume.sh regapp_uploads
# For a database volume, stop the database first (docker compose stop db),
# otherwise the copy may be inconsistent. Prefer backup-db.sh for Postgres.
set -euo pipefail
cd "$(dirname "$0")/.."
VOL=${1:?usage: backup-volume.sh <volume-name>}
docker volume inspect "$VOL" >/dev/null
mkdir -p backups
NAME="${VOL}-$(date +%Y%m%d-%H%M%S).tar.gz"
docker run --rm \
  -v "$VOL":/source:ro \
  -v "$PWD/backups":/backup \
  alpine:3.20 tar czf "/backup/$NAME" -C /source .
echo "Wrote backups/$NAME"
