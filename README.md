# Docker Volumes Workshop

An Angular 22 + Spring Boot 3 + PostgreSQL 16 event-registration app, plus eleven hands-on labs
that teach Docker volumes, bind mounts and tmpfs from first principles to
backup, restore and permissions.

## Quick start

```bash
cp .env.example .env                 # optional - defaults work without it
docker compose up -d --build --wait  # first build downloads Maven deps (~2-4 min)
open http://localhost:4200           # Angular UI (or just browse to it)
```

| URL | What |
| --- | --- |
| http://localhost:4200 | Angular frontend: register + attendee list (nginx) |
| http://localhost:4201 | Angular dev server with live reload (only with `compose.dev.yaml`) |
| http://localhost:8080 | Server-rendered registration form (Spring Boot + Thymeleaf) |
| http://localhost:8080/registrations | Attendee list (shows which container saved each row) |
| http://localhost:8080/api/registrations | JSON API (GET list, POST create as JSON or multipart) |
| http://localhost:8080/actuator/health | Health |
| http://localhost:5050 | pgAdmin (`docker compose --profile tools up -d`) |

## Where the data lives

| Mount | Type | Attached to | Why |
| --- | --- | --- | --- |
| `pgdata` -> `/var/lib/postgresql/data` | named volume | `db` | All database files. Must survive container removal. |
| `./db/init` -> `/docker-entrypoint-initdb.d` | bind mount, read-only | `db` | Schema + seed SQL, run once on an empty `pgdata`. |
| `uploads` -> `/app/uploads` | named volume | `app` | Files attached to registrations. |
| `/tmp` | tmpfs (64 MB) | `app` | Tomcat/JVM scratch; the app's root filesystem is read-only. |
| `/var/cache/nginx`, `/var/run`, `/tmp` | tmpfs | `web` | nginx scratch; the frontend is stateless and read-only, so it has no volumes. |
| `./frontend` -> `/app`, anonymous `/app/node_modules`, `npm-cache` | bind + anonymous + named volume | `web-dev` | Only with `compose.dev.yaml`: live-reload Angular dev server. |
| `pgadmin-data` -> `/var/lib/pgadmin` | named volume | `pgadmin` | pgAdmin settings (optional profile). |
| `./backups` -> `/backups` | bind mount | `backup` | Where `pg_dump` files land (optional profile). |
| `./logs`, `./.../templates` | bind mounts | `app` | Only with `compose.dev.yaml`: live logs and live-edited HTML. |

## Labs

Run from the repo root. Each script prints every command before running it and
pauses between steps (`NO_PAUSE=1 ./labs/01-lose-data.sh` to run straight through).

| Lab | Topic |
| --- | --- |
| `labs/01-lose-data.sh` | The writable layer and why data disappears |
| `labs/02-named-volume.sh` | Create, inspect, reuse and remove named volumes; `-v` vs `--mount` |
| `labs/03-bind-mount.sh` | Bind mounts, live edits, `:ro`, and how they hide image content |
| `labs/04-tmpfs.sh` | Memory-only mounts, size limits |
| `labs/05-share-readonly.sh` | One volume shared by a writer and a read-only reader; `--volumes-from` |
| `labs/06-anonymous-and-prepopulate.sh` | Volume pre-population and orphaned anonymous volumes |
| `labs/07-app-docker-run.sh` | The whole app wired by hand with `docker run` |
| `labs/08-persistence-demo.sh` | Destroy all containers, keep all registrations |
| `labs/09-init-runs-once.sh` | Init scripts run once; backup -> wipe -> re-init -> restore |
| `labs/10-permissions.sh` | UIDs, root-owned files in bind mounts, fixes |
| `labs/11-frontend.sh` | Stateless read-only nginx + tmpfs; bind mount + anonymous `node_modules` volume for dev |
| `labs/12-with-vs-without.sh` | The same app twice, side by side, with and without volumes: `stop`/`start` vs `down`/`up` |
| `labs/cleanup.sh` | Remove everything the labs created |

## With vs without volumes

`compose.no-volumes.yaml` runs the same app as a second project (`regapp-novol`)
with no storage volumes, on ports 4300 (UI), 8180 (API) and 5433 (Postgres), so
it can run next to the normal stack:

```bash
docker compose up -d --build --wait                          # WITH volumes    :4200
docker compose -f compose.no-volumes.yaml up -d --wait       # WITHOUT volumes :4300
```

Register people in both, then `down` and `up` both: the WITH stack keeps
everything, the WITHOUT stack is back to the two seed rows. `labs/12-with-vs-without.sh`
runs the whole comparison.

## Helper scripts

```bash
./scripts/seed.sh 50                         # 50 random registrations via the API
./scripts/psql.sh                            # psql inside the db container
./scripts/backup-db.sh                       # pg_dump -> backups/*.dump
./scripts/restore-db.sh backups/<file>.dump
./scripts/backup-volume.sh regapp_uploads    # tar.gz any volume
./scripts/restore-volume.sh backups/<file>.tar.gz regapp_uploads
docker compose --profile backup run --rm backup   # pg_dump via a Compose service
```

## Development mode

```bash
docker compose -f compose.yaml -f compose.dev.yaml up -d
```

The `web-dev` service runs `ng serve` on http://localhost:4201 with `./frontend`
bind-mounted and an anonymous volume over `node_modules`: edit Angular code and
the browser reloads. Thymeleaf templates are read straight from `registration-app/src/main/resources/templates`
through a bind mount, so editing an `.html` file and refreshing the browser shows
the change with no rebuild. Logs are written to `./logs`. On Linux, first run
`sudo chown 10001:10001 logs` (the app runs as UID 10001).

## Requirements

Docker Engine 24+ or Docker Desktop with Compose v2. No local Java, Maven or
Node: the Dockerfiles build the jar in a Maven container and the Angular app in a
Node container. (Node 22 is only needed to run the frontend outside Docker.) Windows users: run the lab
scripts from WSL2 or Git Bash.
