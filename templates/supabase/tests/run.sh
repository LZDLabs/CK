#!/usr/bin/env bash
# Aplica as migrações num PostgreSQL 17 descartável e roda os testes de segurança.
# Usa Docker, ou um servidor já existente com LZ_TEST_DATABASE_URL (banco vazio!).
set -euo pipefail
cd "$(dirname "$0")/.."
files=(tests/local-auth.sql migrations/*.sql tests/security.sql)
if [[ -n ${LZ_TEST_DATABASE_URL:-} ]]; then
  for f in "${files[@]}"; do psql "$LZ_TEST_DATABASE_URL" -X -q -v ON_ERROR_STOP=1 -f "$f" >/dev/null; done
  echo "supabase: regras de acesso e idempotência OK"; exit 0
fi
command -v docker >/dev/null || { echo "instale Docker ou defina LZ_TEST_DATABASE_URL" >&2; exit 1; }
id="$(docker run -d --rm -e POSTGRES_HOST_AUTH_METHOD=trust --network none postgres:17-alpine)"
trap 'docker stop -t 1 "$id" >/dev/null' EXIT
# O entrypoint sobe um servidor temporário antes do definitivo; TCP só responde no segundo.
for _ in $(seq 60); do docker exec "$id" pg_isready -q -h 127.0.0.1 -U postgres && break; sleep 0.5; done
cat "${files[@]}" | docker exec -i "$id" psql -U postgres -X -q -v ON_ERROR_STOP=1 >/dev/null
echo "supabase: regras de acesso e idempotência OK"
