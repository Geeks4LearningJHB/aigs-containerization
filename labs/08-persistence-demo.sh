#!/usr/bin/env bash
# Lab 8 - The headline demo: destroy every container, keep every registration.
source "$(dirname "$0")/_lib.sh"

step "Bring the stack up with Compose and wait until both services are healthy"
run docker compose up -d --build --wait
run docker compose ps
pause

step "Register three people through the API"
register "Lerato Dlamini"   lerato@example.com  "Volumes deep dive"
register "Johan Botha"      johan@example.com   "Compose in practice"
register "Ayesha Patel"     ayesha@example.com  "Docker fundamentals"
count
pause

step "Register one more through the HTML form WITH a file upload"
printf '%%PDF-1.4\n%% workshop sample attachment\n' > /tmp/sample-cv.pdf
runsh "curl -s -o /dev/null -w '    form POST %{http_code} (302 = saved and redirected)\n' \
  -F fullName='Sipho Nkosi' -F email=sipho@example.com -F sessionTrack='Kubernetes storage' \
  -F attachment=@/tmp/sample-cv.pdf localhost:\${APP_PORT:-8080}/register"
run docker compose exec app ls -l /app/uploads
pause

step "Destroy the containers AND the network (docker compose down)"
run docker compose down
run docker ps -a --filter label=com.docker.compose.project=regapp
note "No containers left. What about the volumes?"
run docker volume ls --filter label=com.docker.compose.project=regapp
pause

step "Bring everything back - new containers, same volumes"
run docker compose up -d --wait
count
run docker compose exec app ls -l /app/uploads
note "Open http://localhost:${WEB_PORT:-4200}/attendees - every row and the uploaded file survived."
pause

step "Contrast: 'down -v' ALSO deletes the named volumes declared in compose.yaml"
note "Skipped by default. To see it:  docker compose down -v && docker compose up -d --wait"
note "You'll be back to the 2 seed rows from db/init/02-seed.sql."
