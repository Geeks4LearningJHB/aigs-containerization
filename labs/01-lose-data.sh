#!/usr/bin/env bash
# Lab 1 - Data written inside a container dies with the container.
source "$(dirname "$0")/_lib.sh"

step "Start a container and write a file into its writable layer"
run docker run -d --name lab1 alpine:3.20 sleep 3600
run docker exec lab1 sh -c 'echo "important data $(date)" > /data.txt && cat /data.txt'
pause

step "docker diff shows what changed in the container's writable layer (A = added)"
run docker diff lab1
pause

step "Stopping keeps the writable layer..."
run docker stop -t 1 lab1
run docker start lab1
run docker exec lab1 cat /data.txt
pause

step "...but removing the container deletes it for good"
run docker rm -f lab1
run docker run --rm alpine:3.20 sh -c 'cat /data.txt || echo "--> /data.txt is gone"'
note "A new container from the same image starts from the clean image layers."
