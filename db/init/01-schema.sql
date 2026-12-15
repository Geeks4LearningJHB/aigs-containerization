-- Runs ONCE: the postgres image executes /docker-entrypoint-initdb.d/*.sql
-- only when /var/lib/postgresql/data (the pgdata volume) is empty.
-- Change this file after the first start and nothing happens until the
-- volume is removed. Part 9 of the workshop demonstrates exactly that.

CREATE TABLE IF NOT EXISTS registrations (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name       VARCHAR(120) NOT NULL,
    email           VARCHAR(200) NOT NULL UNIQUE,
    phone           VARCHAR(30),
    company         VARCHAR(120),
    session_track   VARCHAR(40)  NOT NULL,
    attachment_path VARCHAR(255),
    served_by       VARCHAR(100),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_registrations_created_at ON registrations (created_at DESC);

-- A marker row so you can see WHEN this volume was initialised.
CREATE TABLE IF NOT EXISTS volume_info (
    initialised_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    note           TEXT
);
INSERT INTO volume_info (note) VALUES ('pgdata volume initialised by 01-schema.sql');
