#!/usr/bin/env bash
# Lab 3 - A bind mount maps a host path into the container. Both sides see live changes.
source "$(dirname "$0")/_lib.sh"
mkdir -p /tmp/lab3-site
echo '<h1>Version 1 from the host</h1>' > /tmp/lab3-site/index.html

step "Serve a host folder with nginx through a bind mount"
run docker run -d --name lab3 -p 8088:80 -v /tmp/lab3-site:/usr/share/nginx/html:ro nginx:alpine
sleep 1
run curl -s localhost:8088
pause

step "Edit the file on the HOST - no rebuild, no restart"
runsh "echo '<h1>Version 2 - edited on the host</h1>' > /tmp/lab3-site/index.html"
run curl -s localhost:8088
pause

step "It is read-only (:ro) from inside the container"
runsh "docker exec lab3 sh -c 'echo hack > /usr/share/nginx/html/index.html' || true"
pause

step "Gotcha: a bind mount HIDES whatever the image had at that path"
run docker exec lab3 ls /usr/share/nginx/html
note "nginx's default 50x.html is gone: the host folder is laid over it. Volumes behave differently (Lab 6)."
run docker rm -f lab3
