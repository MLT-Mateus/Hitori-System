#!/bin/sh
# Prepara apenas a primeira instalação. Nunca substitui dados ou chaves.
set -eu
umask 077
root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
base="$root/.runtime"
target="$base/supabase"
rev=$(cat "$root/infra/supabase/revision")
if [ -d "$target" ]; then
  [ "$(cat "$target/.revision")" = "$rev" ] || { echo "Consulte o guia de atualização."; exit 1; }
  echo "Supabase já preparado."
  exit 0
fi
mkdir -p "$base"
stage=$(mktemp -d "$base/preparo.XXXXXX")
git -C "$stage" init -q
git -C "$stage" sparse-checkout set docker
git -C "$stage" fetch --depth=1 --filter=blob:none https://github.com/supabase/supabase.git "$rev"
git -C "$stage" -c core.autocrlf=false checkout -q --detach FETCH_HEAD
[ "$(git -C "$stage" rev-parse HEAD)" = "$rev" ]
cd "$stage/docker"
cp .env.example .env
# Publicação independente dos arquivos de configuração. O diretório pai é privado.
chmod -R a+rX volumes
sh utils/generate-keys.sh --update-env >/dev/null
sh utils/add-new-auth-keys.sh --update-env >/dev/null
grep -q '^SUPABASE_PUBLISHABLE_KEY=.' .env
grep -q '^ *GOTRUE_JWT_KEYS:' docker-compose.yml
printf '%s\n' "$rev" > .revision
mv -T "$stage/docker" "$target"
echo "Supabase preparado em .runtime/supabase. Guarde as chaves com o backup."
