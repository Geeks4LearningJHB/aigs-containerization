#!/usr/bin/env bash
# Lab 5 - One volume, many containers: a writer and a read-only reader.
source "$(dirname "$0")/_lib.sh"
run docker volume create lab5-shared

step "Writer appends a line every second"
run docker run -d --name lab5-writer -v lab5-shared:/out alpine:3.20 sh -c 'while true; do date >> /out/ticks.log; sleep 1; done'
pause

step "Reader mounts the SAME volume read-only and follows the file"
note "Press Ctrl+C after a few lines."
runsh 'timeout 5 docker run --rm -v lab5-shared:/in:ro alpine:3.20 tail -f /in/ticks.log || true'
pause

step "The reader cannot write"
runsh "docker run --rm -v lab5-shared:/in:ro alpine:3.20 sh -c 'echo x >> /in/ticks.log' || true"
pause

step "--volumes-from copies ALL mounts of another container (handy for backups)"
run docker run --rm --volumes-from lab5-writer alpine:3.20 sh -c 'wc -l /out/ticks.log'

run docker rm -f lab5-writer
run docker volume rm lab5-shared
note "Docker does no locking: two writers to one file is YOUR problem. Never share one Postgres data dir between two Postgres containers."
