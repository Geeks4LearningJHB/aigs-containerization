#!/usr/bin/env bash
# Lab 7 - The registration app wired up BY HAND: network, two volumes, a bind mount, a tmpfs.
# Lab 8 does the same with one compose.yaml. Seeing this first shows what Compose saves you.
source "$(dirname "$0")/_lib.sh"

step "Build the app image (multi-stage: Maven inside Docker, no local Java needed)"
run docker build -t registration-app:1.0 registration-app
pause

step "Create a network and the two named volumes"
run docker network create regnet
run docker volume create reg-pgdata
run docker volume create reg-uploads
pause

step "Start Postgres: data in a named volume, init SQL from a read-only bind mount"
run docker run -d --name reg-db --network regnet \
  -e POSTGRES_DB=registrations -e POSTGRES_USER=workshop -e POSTGRES_PASSWORD=workshop \
  --health-cmd "pg_isready -U workshop -d registrations" --health-interval 3s \
  --mount type=volume,source=reg-pgdata,target=/var/lib/postgresql/data \
  --mount type=bind,source="$PWD/db/init",target=/docker-entrypoint-initdb.d,readonly \
  postgres:16-alpine
wait_healthy reg-db
pause

step "Start the app: uploads volume, read-only root filesystem, tmpfs for /tmp"
run docker run -d --name reg-app --network regnet -p 8080:8080 \
  -e DB_URL=jdbc:postgresql://reg-db:5432/registrations \
  -e DB_USER=workshop -e DB_PASSWORD=workshop \
  -v reg-uploads:/app/uploads \
  --read-only --tmpfs /tmp:size=64m,mode=1777 \
  registration-app:1.0
wait_healthy reg-app
note "Open http://localhost:8080 and register yourself."
pause

step "Where is everything mounted?"
runsh "docker inspect reg-app --format '{{range .Mounts}}{{printf \"%-7s %-12s -> %s (rw=%v)\" .Type .Name .Destination .RW}}{{println}}{{end}}'"
runsh "docker inspect reg-db  --format '{{range .Mounts}}{{printf \"%-7s %-12s -> %s (rw=%v)\" .Type .Name .Destination .RW}}{{println}}{{end}}'"
pause

step "Clean up the containers and network. The volumes stay."
run docker rm -f reg-app reg-db
run docker network rm regnet
run docker volume ls --filter name=reg-
note "Run this lab again and your registrations are still there. Remove them with:"
note "  docker volume rm reg-pgdata reg-uploads"
