#!/usr/bin/env bash
# Remove everything the labs created. Asks before deleting the app's data volumes.
source "$(dirname "$0")/_lib.sh"

step "Lab containers, networks and volumes"
docker rm -f lab1 lab2-holder lab3 lab4 lab5-writer lab6-pg reg-app reg-db 2>/dev/null || true
docker network rm regnet 2>/dev/null || true
docker volume rm lab2-data lab5-shared lab6-html 2>/dev/null || true
docker compose -f compose.no-volumes.yaml down -v 2>/dev/null || true
rm -rf /tmp/lab12-cv.pdf /tmp/lab3-site /tmp/lab10-out /tmp/sample-cv.pdf db/init/03-added-later.sql 2>/dev/null || true
note "done"

read -rp "Also delete the registration app's volumes (all registrations and uploads)? [y/N] " a
if [[ "$a" =~ ^[Yy]$ ]]; then
  run docker compose -f compose.yaml -f compose.dev.yaml --profile tools --profile backup down -v --remove-orphans
  docker volume rm reg-pgdata reg-uploads 2>/dev/null || true
else
  run docker compose -f compose.yaml -f compose.dev.yaml --profile tools --profile backup down --remove-orphans
  note "Volumes kept:"; docker volume ls --filter label=workshop=docker-volumes
fi
