#!/bin/sh
set -eu
HITORI_ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
export HITORI_ROOT
base="$HITORI_ROOT/.runtime/supabase"
[ -f "$base/.revision" ] && [ -f "$HITORI_ROOT/.env" ] || { echo "Siga os guias 03 e 04."; exit 1; }
exec docker compose -p hitori-system --project-directory "$base" \
  --env-file "$base/.env" --env-file "$HITORI_ROOT/.env" \
  -f "$base/docker-compose.yml" -f "$HITORI_ROOT/compose.yaml" "$@"
