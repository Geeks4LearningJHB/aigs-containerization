#!/usr/bin/env bash
# Shared helpers for the lab scripts.
#   run <cmd...>   print the command in colour, then run it
#   step "text"    print a heading
#   pause          wait for Enter (skip with NO_PAUSE=1)
set -euo pipefail
cd "$(dirname "$0")/.."   # always run from the workshop root

B=$'\e[1m'; C=$'\e[36m'; Y=$'\e[33m'; G=$'\e[32m'; N=$'\e[0m'

step()  { printf '\n%s==> %s%s\n' "$B$Y" "$*" "$N"; }
note()  { printf '%s    %s%s\n' "$G" "$*" "$N"; }
run()   { printf '%s$ %s%s\n' "$C" "$*" "$N"; "$@"; }
runsh() { printf '%s$ %s%s\n' "$C" "$*" "$N"; bash -c "$*"; }
pause() { [[ "${NO_PAUSE:-0}" == 1 ]] && return 0; read -rp "    [Enter] to continue " _; }

# Count registrations through the app's JSON API.
count() { curl -s "localhost:${APP_PORT:-8080}/api/registrations/count"; echo; }

# Create one registration through the JSON API.
register() { # register "Full Name" email "Track"
  curl -s -o /dev/null -w "    POST %{http_code}  $2\n" -X POST "localhost:${APP_PORT:-8080}/api/registrations" \
    -H 'Content-Type: application/json' \
    -d "{\"fullName\":\"$1\",\"email\":\"$2\",\"sessionTrack\":\"$3\"}"
}

# Wait until a container's healthcheck reports healthy.
wait_healthy() { # wait_healthy <container>
  printf '    waiting for %s to be healthy' "$1"
  for _ in $(seq 1 60); do
    s=$(docker inspect -f '{{.State.Health.Status}}' "$1" 2>/dev/null || echo missing)
    [[ "$s" == healthy ]] && { echo " - ok"; return 0; }
    printf '.'; sleep 2
  done
  echo " - timed out"; docker logs --tail 30 "$1"; return 1
}
