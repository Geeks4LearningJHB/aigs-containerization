#!/usr/bin/env bash
# Lab 10 - Who owns the files? UIDs across volumes and bind mounts.
source "$(dirname "$0")/_lib.sh"

step "Inside the volumes, ownership is by NUMBER (UID:GID), not by name"
run docker compose up -d --wait
run docker run --rm -v regapp_uploads:/v alpine:3.20 ls -ln /v
note "10001 = the 'app' user from the Dockerfile."
run docker run --rm -v regapp_pgdata:/v alpine:3.20 ls -lnd /v
note "70 = the 'postgres' user in the Alpine postgres image (999 in the Debian image)."
pause

step "Bind mounts keep HOST ownership. Containers running as root create root-owned files"
mkdir -p /tmp/lab10-out
run docker run --rm -v /tmp/lab10-out:/out alpine:3.20 touch /out/made-by-root
run ls -ln /tmp/lab10-out
note "On Linux you now need sudo to delete that file. Docker Desktop (Mac/Windows) maps it to your user."
pause

step "A non-root container may not be able to write to a host folder at all"
runsh "docker run --rm --user 10001:10001 -v /tmp/lab10-out:/out alpine:3.20 touch /out/made-by-10001 || echo '--> Permission denied (expected on Linux)'"
pause

step "Fix 1: run the container as YOUR uid/gid"
run docker run --rm --user "$(id -u):$(id -g)" -v /tmp/lab10-out:/out alpine:3.20 touch /out/made-by-me
run ls -ln /tmp/lab10-out
note "Fix 2: give the folder to the container's uid:  sudo chown 10001:10001 ./logs"
note "Fix 3: prefer a NAMED volume - its ownership comes from the image (Lab 6)."
runsh "docker run --rm -v /tmp/lab10-out:/out alpine:3.20 rm -f /out/made-by-root"
