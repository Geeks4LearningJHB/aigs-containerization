#!/usr/bin/env bash
# Lab 2 - A named volume outlives every container that uses it.
source "$(dirname "$0")/_lib.sh"

step "Create a named volume and look at it"
run docker volume create --label workshop=lab2 lab2-data
run docker volume ls --filter label=workshop=lab2
run docker volume inspect lab2-data
note "Mountpoint is a folder Docker manages on the HOST (inside the VM on Docker Desktop)."
pause

step "Write into it from one container, which then disappears (--rm)"
run docker run --rm -v lab2-data:/data alpine:3.20 sh -c 'echo "written by container A at $(date)" >> /data/log.txt'
pause

step "Read it from a completely different container"
run docker run --rm -v lab2-data:/data alpine:3.20 cat /data/log.txt
pause

step "Same thing with the long --mount syntax (stricter, clearer)"
run docker run --rm --mount type=volume,source=lab2-data,target=/data alpine:3.20 sh -c 'echo "written by container B" >> /data/log.txt; cat /data/log.txt'
pause

step "A volume in use cannot be removed"
run docker run -d --name lab2-holder -v lab2-data:/data alpine:3.20 sleep 3600
runsh 'docker volume rm lab2-data || true'
run docker rm -f lab2-holder
run docker volume rm lab2-data
note "Volumes are removed only when YOU say so."
