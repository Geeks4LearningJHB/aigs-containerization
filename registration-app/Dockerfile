# syntax=docker/dockerfile:1

# ---------- Stage 1: build the jar with Maven ----------
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src

# Copy the pom first so dependency downloads are cached in their own layer.
COPY pom.xml .
# A BuildKit cache mount keeps ~/.m2 between builds. It is a build-time
# "volume": it never ends up in the image.
RUN --mount=type=cache,target=/root/.m2 mvn -B -q dependency:go-offline

COPY src ./src
RUN --mount=type=cache,target=/root/.m2 mvn -B -q -DskipTests package

# ---------- Stage 2: small runtime image ----------
FROM eclipse-temurin:21-jre-alpine

# Run as a fixed, non-root UID/GID. Fixed numbers matter for volumes: the
# files the app writes into /app/uploads will be owned by 10001 on the host.
ARG APP_UID=10001
ARG APP_GID=10001
RUN addgroup -S -g ${APP_GID} app && adduser -S -D -H -u ${APP_UID} -G app app

WORKDIR /app

# Create the upload directory IN THE IMAGE and give it to the app user.
# When an EMPTY named volume is first mounted here, Docker copies this
# directory's contents AND its ownership into the volume. That is why the
# non-root app can write to a brand-new volume without any chown step.
RUN mkdir -p /app/uploads && chown -R app:app /app

COPY --from=build --chown=app:app /src/target/registration-app.jar /app/app.jar

# Documents the intent: data written here must outlive the container.
# If you run the image WITHOUT -v for this path, Docker creates an
# anonymous volume (see Part 3, Lab 6 in the guide).
VOLUME ["/app/uploads"]

USER app
EXPOSE 8080

ENV UPLOAD_DIR=/app/uploads \
    JAVA_OPTS="-XX:MaxRAMPercentage=75 -XX:+ExitOnOutOfMemoryError"

HEALTHCHECK --interval=10s --timeout=3s --start-period=40s --retries=5 \
  CMD wget -qO- http://localhost:8080/actuator/health/readiness | grep -q UP || exit 1

ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -jar /app/app.jar"]
