#!/usr/bin/env bash
# Lab 4 - tmpfs: memory-backed, never written to disk, gone on stop.
source "$(dirname "$0")/_lib.sh"

step "Start a container with a 16 MB tmpfs at /scratch"
run docker run -d --name lab4 --tmpfs /scratch:size=16m,mode=1777 alpine:3.20 sleep 3600
run docker exec lab4 sh -c 'df -h /scratch; echo secret-token > /scratch/token; cat /scratch/token'
pause

step "It is not in the writable layer, so docker diff does not show it"
run docker diff lab4
pause

step "Restart: tmpfs content is gone"
run docker restart -t 1 lab4
runsh "docker exec lab4 cat /scratch/token || echo '--> gone after restart'"
pause

step "The size limit is enforced"
runsh "docker exec lab4 sh -c 'dd if=/dev/zero of=/scratch/big bs=1M count=32' || true"
run docker rm -f lab4
