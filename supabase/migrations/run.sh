#!/bin/sh
set -eu
for sql in /migrations/[0-9]*.sql; do
  name=$(basename "$sql")
  psql -X -v ON_ERROR_STOP=1 -v migration="$name" -v source="$sql" <<'SQL'
BEGIN;
SELECT pg_advisory_xact_lock(7443901);
CREATE SCHEMA IF NOT EXISTS hitori_internal;
CREATE TABLE IF NOT EXISTS hitori_internal.migrations (name text PRIMARY KEY, applied_at timestamptz NOT NULL DEFAULT now());
SELECT NOT EXISTS (SELECT FROM hitori_internal.migrations WHERE name = :'migration') AS pending \gset
\if :pending
\i :source
INSERT INTO hitori_internal.migrations(name) VALUES (:'migration');
\endif
COMMIT;
SQL
done
