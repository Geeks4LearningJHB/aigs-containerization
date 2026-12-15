#!/usr/bin/env bash
# Lab 12 - The same app twice, side by side: WITH volumes and WITHOUT.
# Do the same things to both stacks and watch where the data survives.
#
#   WITH     project regapp        UI :4200  API :8080   (compose.yaml)
#   WITHOUT  project regapp-novol  UI :4300  API :8180   (compose.no-volumes.yaml)
source "$(dirname "$0")/_lib.sh"
NOVOL=(docker compose -f compose.no-volumes.yaml)

count_both() {
  printf '    WITH volumes    (:8080) %s\n' "$(curl -s localhost:8080/api/registrations/count)"
  printf '    WITHOUT volumes (:8180) %s\n' "$(curl -s localhost:8180/api/registrations/count)"
}
register_both() { # register_both "Full Name" email
  for port in 8080 8180; do
    curl -s -o /dev/null -w "    :$port POST %{http_code}  $2\n" -X POST "localhost:$port/api/registrations" \
      -H 'Content-Type: application/json' \
      -d "{\"fullName\":\"$1\",\"email\":\"$2\",\"sessionTrack\":\"Volumes deep dive\"}"
  done
}
upload_both() {
  printf '%%PDF-1.4\n%% lab 12 sample\n' > /tmp/lab12-cv.pdf
  for port in 8080 8180; do
    curl -s -o /dev/null -w "    :$port upload %{http_code}\n" -X POST "localhost:$port/api/registrations" \
      -F fullName='Sipho Nkosi' -F email=sipho@example.com -F sessionTrack='Kubernetes storage' \
      -F attachment=@/tmp/lab12-cv.pdf
  done
}
uploads_both() {
  printf '    WITH:    '; docker compose exec -T app sh -c 'ls /app/uploads | wc -l' | tr -d '\n'; echo ' file(s) in /app/uploads (volume)'
  printf '    WITHOUT: '; "${NOVOL[@]}" exec -T app sh -c 'ls /app/data/uploads 2>/dev/null | wc -l' | tr -d '\n'; echo ' file(s) in /app/data/uploads (writable layer)'
}

step "Start both stacks (the WITHOUT stack reuses the images the WITH stack builds)"
run docker compose up -d --build --wait
run "${NOVOL[@]}" up -d --wait
note "Open both side by side:  http://localhost:4200  and  http://localhost:4300"
pause

step "Where does each database keep its files?"
runsh "docker inspect regapp-db-1       --format 'WITH:    {{range .Mounts}}{{.Type}} {{.Name}} -> {{.Destination}}; {{end}}'"
runsh "docker inspect regapp-novol-db-1 --format 'WITHOUT: {{range .Mounts}}{{.Type}} {{.Name}} -> {{.Destination}}; {{end}}'"
runsh "docker inspect regapp-novol-db-1 --format 'WITHOUT PGDATA: {{range .Config.Env}}{{println .}}{{end}}' | grep PGDATA"
note "WITH: the pgdata named volume. WITHOUT: PGDATA is a plain folder in the container's writable layer."
note "(The WITHOUT db may still list an anonymous volume at /var/lib/postgresql/data: the image declares it,"
note " Docker always creates it, but nothing is written there because PGDATA points elsewhere.)"
pause

step "Do the same thing to both: register two people, upload one file"
register_both "Lerato Dlamini" lerato@example.com
register_both "Johan Botha"    johan@example.com
upload_both
count_both
uploads_both
pause

step "Round 1: stop and start (the SAME containers come back)"
run docker compose stop
run "${NOVOL[@]}" stop
run docker compose start
run "${NOVOL[@]}" start
sleep 3; docker compose up -d --wait >/dev/null; "${NOVOL[@]}" up -d --wait >/dev/null
count_both
note "Both kept everything: stopping does not delete a container's writable layer."
pause

step "Round 2: down and up (containers are REMOVED and created fresh)"
run docker compose down
run "${NOVOL[@]}" down
run docker compose up -d --wait
run "${NOVOL[@]}" up -d --wait
count_both
uploads_both
note "WITH volumes: all 5 rows and the upload are back."
note "WITHOUT volumes: back to the 2 seed rows, upload gone. The new db container found an"
note "empty data folder, so the init scripts ran again and seeded a brand-new database."
pause

step "Why it matters: every upgrade, crash recovery or config change is a 'down and up'"
note "Changing an image tag, an env var or a port makes Compose REPLACE the container."
note "Try it:  docker compose -f compose.no-volumes.yaml up -d --force-recreate app db"
pause

step "Clean up the WITHOUT stack (and its unused anonymous volumes)"
run "${NOVOL[@]}" down -v
note "The WITH stack keeps running with your data."
