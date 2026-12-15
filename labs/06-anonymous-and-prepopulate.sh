#!/usr/bin/env bash
# Lab 6 - Pre-population of empty volumes, and anonymous volumes.
source "$(dirname "$0")/_lib.sh"

step "An EMPTY named volume mounted over an image path gets that path's contents copied in"
run docker volume create lab6-html
run docker run --rm -v lab6-html:/usr/share/nginx/html nginx:alpine ls -l /usr/share/nginx/html
note "index.html and 50x.html came from the image. Compare with the bind mount in Lab 3."
pause

step "It only happens once: a volume that already has data is used as-is"
run docker run --rm -v lab6-html:/usr/share/nginx/html alpine:3.20 sh -c 'rm /usr/share/nginx/html/50x.html; echo custom > /usr/share/nginx/html/index.html'
run docker run --rm -v lab6-html:/usr/share/nginx/html nginx:alpine sh -c 'ls /usr/share/nginx/html; cat /usr/share/nginx/html/index.html'
note "Gotcha: upgrading the IMAGE does not refresh files in an existing volume."
run docker volume rm lab6-html
pause

step "Anonymous volumes: postgres declares VOLUME /var/lib/postgresql/data"
run docker image inspect postgres:16-alpine --format '{{json .Config.Volumes}}'
run docker run -d --name lab6-pg -e POSTGRES_PASSWORD=x postgres:16-alpine
sleep 2
runsh "docker inspect lab6-pg --format '{{range .Mounts}}{{.Type}} {{.Name}} -> {{.Destination}}{{println}}{{end}}'"
note "That long hex name is an anonymous volume Docker created for you."
pause

step "docker rm WITHOUT -v leaves it behind as an orphan (dangling) volume"
ANON=$(docker inspect lab6-pg --format '{{range .Mounts}}{{if eq .Type "volume"}}{{.Name}}{{end}}{{end}}')
run docker rm -f lab6-pg
run docker volume ls --filter dangling=true
note "These pile up over time. 'docker rm -v' removes a container's anonymous volumes with it,"
note "and 'docker volume prune' removes ALL dangling anonymous volumes on the machine (add --all for unused named ones)."
note "Here we only remove the one this lab created:"
run docker volume rm "$ANON"
