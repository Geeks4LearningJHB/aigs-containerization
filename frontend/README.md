# Registration frontend (Angular)

Angular 22 single-page app for the workshop's registration API.

| Page | What it does |
| --- | --- |
| `/register` | Reactive form with validation and an optional PDF/PNG/JPG upload (max 5 MB), sent as multipart to `POST /api/registrations` |
| `/attendees` | Lists registrations from `GET /api/registrations`, links uploads at `/files/<name>` |

All API calls use relative URLs (`/api`, `/files`):

- **In Docker** (`docker compose up`): nginx serves the built app on http://localhost:4200 and proxies `/api` and `/files` to the `app` container (`nginx.conf`).
- **Locally** (`npm start`): `ng serve` on http://localhost:4200 proxies to http://localhost:8080 (`proxy.conf.mjs`). Set `API_URL` to point elsewhere.
- **Dev container** (`docker compose -f compose.yaml -f compose.dev.yaml up -d`): `web-dev` runs `ng serve` on http://localhost:4201 with your source bind-mounted, so edits reload live.

```bash
npm ci
npm start          # dev server with proxy
npm run build      # production build -> dist/frontend/browser
```
