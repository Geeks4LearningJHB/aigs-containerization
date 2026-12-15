#!/usr/bin/env bash
# Lab 9 - Init scripts run only on an EMPTY data volume. Then a safe way to re-initialise.
source "$(dirname "$0")/_lib.sh"
PSQL=(docker compose exec -T db psql -U workshop -d registrations)

step "When was this pgdata volume initialised?"
run docker compose up -d --wait
run "${PSQL[@]}" -c "SELECT * FROM volume_info;"
pause

step "Add a NEW init script that creates a 'sponsors' table"
cat > db/init/03-added-later.sql <<'SQL'
CREATE TABLE IF NOT EXISTS sponsors (id SERIAL PRIMARY KEY, name TEXT NOT NULL);
INSERT INTO sponsors (name) VALUES ('Added by 03-added-later.sql');
SQL
run cat db/init/03-added-later.sql
pause

step "Recreate the db container. Is the table there?"
run docker compose up -d --force-recreate --wait db
runsh "docker compose exec -T db psql -U workshop -d registrations -c 'SELECT * FROM sponsors;' || true"
note "No. The entrypoint saw an existing database in the volume and skipped /docker-entrypoint-initdb.d."
pause

step "Safe re-initialisation: back up -> wipe the volume -> re-init -> restore"
run ./scripts/backup-db.sh
DUMP=$(ls -t backups/*.dump | head -1)
run docker compose down -v
run docker compose up -d --wait
run "${PSQL[@]}" -c "SELECT * FROM sponsors;"
run "${PSQL[@]}" -c "SELECT * FROM volume_info;"
note "Fresh volume -> all init scripts ran, including 03. Now bring the registrations back:"
run ./scripts/restore-db.sh "$DUMP"
count
pause

step "Tidy up: remove the extra init script so later labs start clean"
run rm db/init/03-added-later.sql
note "In real projects use a migration tool (Flyway, Liquibase) for schema changes;"
note "init scripts are for first-time bootstrap only."
