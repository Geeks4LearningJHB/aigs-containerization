#!/usr/bin/env bash
# Create N random registrations through the API (default 20).
#   ./scripts/seed.sh 50
set -euo pipefail
N=${1:-20}; PORT=${APP_PORT:-8080}
TRACKS=("Docker fundamentals" "Volumes deep dive" "Compose in practice" "Kubernetes storage")
FIRST=(Thabo Naledi Ruan Zanele Kagiso Megan Sibusiso Aisha Werner Precious Lindiwe Yusuf)
LAST=(Mahlangu Naidoo Pretorius Khumalo Mokoena Adams Ndlovu Jacobs Smit Molefe)
for _ in $(seq 1 "$N"); do
  f=${FIRST[RANDOM % ${#FIRST[@]}]}; l=${LAST[RANDOM % ${#LAST[@]}]}
  t=${TRACKS[RANDOM % ${#TRACKS[@]}]}
  e="$(echo "$f.$l" | tr 'A-Z' 'a-z').$RANDOM@example.com"
  curl -s -o /dev/null -w "%{http_code} $e\n" -X POST "localhost:$PORT/api/registrations" \
    -H 'Content-Type: application/json' \
    -d "{\"fullName\":\"$f $l\",\"email\":\"$e\",\"sessionTrack\":\"$t\"}"
done
curl -s "localhost:$PORT/api/registrations/count"; echo
