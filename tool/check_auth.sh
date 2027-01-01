#!/usr/bin/env bash
# Run against disposable containers only. Never forward production credentials.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d /tmp/notesy-check-XXXXXX)
network=$(basename "$work")
database="$network-db"
auth="$network-auth"
cleanup() {
  docker stop "$auth" "$database" >/dev/null 2>&1 || true
  docker network rm "$network" >/dev/null 2>&1 || true
  rm -rf -- "$work"
}
trap cleanup EXIT
docker network create "$network" >/dev/null
POSTGRES_PASSWORD=$(openssl rand -hex 24)
GOTRUE_JWT_SECRET=$(openssl rand -hex 48)
GOTRUE_DB_DATABASE_URL="postgres://postgres:$POSTGRES_PASSWORD@$database:5432/postgres?search_path=auth&sslmode=disable"
export POSTGRES_PASSWORD GOTRUE_JWT_SECRET GOTRUE_DB_DATABASE_URL
docker run --rm -d --name "$database" --network "$network" \
  -e POSTGRES_PASSWORD postgres:16-alpine >/dev/null
for _ in {1..60}; do
  if docker exec "$database" pg_isready -h 127.0.0.1 -U postgres >/dev/null; then break; fi
  sleep 1
done
docker exec "$database" psql -U postgres -v ON_ERROR_STOP=1 -c 'CREATE SCHEMA auth;'
docker run --rm -d --network "$network" --name "$auth" \
  -p 127.0.0.1:15499:9999 -e GOTRUE_JWT_SECRET -e GOTRUE_DB_DATABASE_URL \
  -e GOTRUE_DB_DRIVER=postgres -e GOTRUE_API_HOST=0.0.0.0 -e GOTRUE_API_PORT=9999 \
  -e API_EXTERNAL_URL=http://127.0.0.1:15499 -e GOTRUE_SITE_URL=http://127.0.0.1:15499 \
  -e GOTRUE_JWT_AUD=authenticated -e GOTRUE_JWT_DEFAULT_GROUP_NAME=authenticated \
  -e GOTRUE_EXTERNAL_EMAIL_ENABLED=true -e GOTRUE_MAILER_AUTOCONFIRM=true \
  supabase/gotrue:v2.177.0 >/dev/null
unset POSTGRES_PASSWORD GOTRUE_JWT_SECRET GOTRUE_DB_DATABASE_URL
export no_proxy=localhost,127.0.0.1
export XDG_DATA_HOME="$work"
curl --retry 15 --retry-delay 1 --retry-all-errors --silent --show-error --fail \
  http://127.0.0.1:15499/health >/dev/null
flutter test --no-pub --reporter expanded tool/auth_live.dart
