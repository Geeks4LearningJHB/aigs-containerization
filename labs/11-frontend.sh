#!/usr/bin/env bash
# Lab 11 - The Angular frontend: a stateless container (read-only + tmpfs),
# then a dev container that needs a bind mount AND an anonymous volume.
source "$(dirname "$0")/_lib.sh"

step "Start the whole stack, frontend included"
run docker compose up -d --build --wait
note "Angular UI: http://localhost:${WEB_PORT:-4200}  (nginx proxies /api and /files to the app)"
pause

step "The web container has NO volumes - only tmpfs mounts"
runsh "docker inspect regapp-web-1 --format '{{range .Mounts}}{{printf \"%-6s -> %s\" .Type .Destination}}{{println}}{{end}}'"
runsh "docker inspect regapp-web-1 --format 'tmpfs: {{json .HostConfig.Tmpfs}}  read-only root: {{.HostConfig.ReadonlyRootfs}}'"
note "The built Angular files are baked into the image. Nothing it holds needs to survive."
pause

step "Prove it: the root filesystem refuses writes, the tmpfs accepts them"
runsh "docker compose exec web sh -c 'touch /usr/share/nginx/html/hack.txt' || echo '--> read-only, as intended'"
run docker compose exec web sh -c 'touch /tmp/scratch && ls -l /tmp/scratch'
pause

step "Recreate it: nothing is lost, because there was nothing to lose"
run docker compose up -d --force-recreate --wait web
count
note "Registrations come from the app + pgdata volume, not from the web container."
pause

step "Dev mode: ng serve with your source bind-mounted (first start runs npm install)"
run docker compose -f compose.yaml -f compose.dev.yaml up -d web-dev
runsh "docker inspect regapp-web-dev-1 --format '{{range .Mounts}}{{printf \"%-6s %-12.12s -> %s\" .Type .Name .Destination}}{{println}}{{end}}'"
note "bind   ./frontend   -> /app               your source, live"
note "volume <hex>        -> /app/node_modules  ANONYMOUS: keeps Linux node_modules inside the container"
note "volume npm-cache    -> /root/.npm         named: faster installs next time"
note "Open http://localhost:4201 once 'compiled successfully' shows in: docker compose -f compose.yaml -f compose.dev.yaml logs -f web-dev"
note "Edit frontend/src/app/register/register.html and watch the browser reload."
pause

step "Gotcha: --renew-anon-volumes gives node_modules a fresh, empty volume"
note "After changing package.json run:  docker compose -f compose.yaml -f compose.dev.yaml up -d -V web-dev"
note "Without -V the OLD anonymous volume is re-attached and still holds the old packages."
