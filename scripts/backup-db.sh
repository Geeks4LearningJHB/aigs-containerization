#!/usr/bin/env bash
# Logical backup of the registrations database (consistent while the app keeps running).
#   ./scripts/backup-db.sh            -> backups/registrations-YYYYmmdd-HHMMSS.dump
set -euo pipefail
cd "$(dirname "$0")/.."
DB=${POSTGRES_DB:-registrations}; USER=${POSTGRES_USER:-workshop}
mkdir -p backups
OUT="backups/${DB}-$(date +%Y%m%d-%H%M%S).dump"
# -T: no TTY, so the binary dump streams cleanly to the host through stdout.
docker compose exec -T db pg_dump -U "$USER" -d "$DB" --format=custom > "$OUT"
echo "Wrote $OUT ($(du -h "$OUT" | cut -f1))"
