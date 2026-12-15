#!/usr/bin/env bash
# Restore a dump made by backup-db.sh into the running db service.
#   ./scripts/restore-db.sh backups/registrations-20261214-101500.dump
set -euo pipefail
cd "$(dirname "$0")/.."
FILE=${1:?usage: restore-db.sh <dump-file>}
DB=${POSTGRES_DB:-registrations}; USER=${POSTGRES_USER:-workshop}
# --clean --if-exists drops each object before recreating it, so this works
# on a database that already has the seed schema in it.
docker compose exec -T db pg_restore -U "$USER" -d "$DB" --clean --if-exists --no-owner < "$FILE"
echo "Restored $FILE into $DB"
