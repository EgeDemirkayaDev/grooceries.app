#!/usr/bin/env bash
# Şemayı geçici bir PostgreSQL üzerinde dener. Supabase hesabına dokunmaz.
set -euo pipefail
cd "$(dirname "$0")/.."
ad="grooceries-test-$$"
podman run -d --rm --name "$ad" --network none -e POSTGRES_HOST_AUTH_METHOD=trust \
  docker.io/library/postgres:17-alpine >/dev/null
trap 'podman stop -t 1 "$ad" >/dev/null' EXIT
for _ in $(seq 60); do
  podman exec "$ad" pg_isready -q -h 127.0.0.1 -U postgres && break
  sleep 0.5
done
cat tests/00_supabase_taklidi.sql migrations/*.sql tests/yetki_testi.sql |
  podman exec -i "$ad" psql -h 127.0.0.1 -U postgres -qAt -v ON_ERROR_STOP=1 2>&1
