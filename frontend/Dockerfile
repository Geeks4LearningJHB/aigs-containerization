# syntax=docker/dockerfile:1

# ---------- Stage 1: build the Angular app ----------
FROM node:22-alpine AS build
WORKDIR /src

# Install dependencies first so this layer is cached until package*.json change.
# The cache mount keeps npm's download cache between builds; it never lands in the image.
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci --no-audit --no-fund

COPY . .
RUN npx ng build --configuration production

# ---------- Stage 2: serve it with nginx ----------
FROM nginx:stable-alpine

# Our site config: static files + proxy for /api and /files to the Spring Boot app.
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/dist/frontend/browser /usr/share/nginx/html

# No VOLUME here on purpose: the frontend holds no state. compose.yaml runs it
# read-only and gives nginx tmpfs mounts for the few places it must write.
EXPOSE 80
HEALTHCHECK --interval=10s --timeout=3s --start-period=10s --retries=5 \
  CMD wget -qO- http://127.0.0.1/ >/dev/null || exit 1
