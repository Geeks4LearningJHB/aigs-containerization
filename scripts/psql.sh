#!/usr/bin/env bash
# Open psql inside the db container.   ./scripts/psql.sh   or   ./scripts/psql.sh -c 'select count(*) from registrations'
cd "$(dirname "$0")/.." || exit 1
exec docker compose exec db psql -U "${POSTGRES_USER:-workshop}" -d "${POSTGRES_DB:-registrations}" "$@"
