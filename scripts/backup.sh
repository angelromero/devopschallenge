#!/usr/bin/env sh
# Respaldo lógico de PostgreSQL (pg_dump custom format).
# Uso (desde el host, con compose arriba):
#   ./scripts/backup.sh
# O dentro de la red Docker:
#   docker compose exec -T db sh -c '...'  (este script lo orquesta)

set -eu

ROOT_DIR="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
BACKUP_DIR="${BACKUP_DIR:-$ROOT_DIR/backups}"
TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_FILE="${BACKUP_DIR}/reservas_${TIMESTAMP}.dump"

mkdir -p "$BACKUP_DIR"

# Carga .env si existe (sin exportar a shell padre de forma peligrosa).
if [ -f "$ROOT_DIR/.env" ]; then
  # shellcheck disable=SC1091
  set -a
  . "$ROOT_DIR/.env"
  set +a
fi

DB_NAME="${DB_NAME:-${POSTGRES_DB:-reservas}}"
DB_USER="${DB_USER:-${POSTGRES_USER:-reservas}}"
DB_PASSWORD="${DB_PASSWORD:-${POSTGRES_PASSWORD:-}}"
if [ -z "${COMPOSE:-}" ]; then
  if docker compose version >/dev/null 2>&1; then
    COMPOSE="docker compose"
  else
    COMPOSE="docker-compose"
  fi
fi

if [ -z "$DB_PASSWORD" ]; then
  echo "DB_PASSWORD / POSTGRES_PASSWORD no definido." >&2
  exit 1
fi

echo "Iniciando respaldo -> $OUT_FILE"
START="$(date +%s)"

$COMPOSE exec -T -e PGPASSWORD="$DB_PASSWORD" db \
  pg_dump -U "$DB_USER" -d "$DB_NAME" -Fc -f /tmp/backup.dump

$COMPOSE cp "db:/tmp/backup.dump" "$OUT_FILE"
$COMPOSE exec -T db rm -f /tmp/backup.dump

END="$(date +%s)"
SIZE="$(wc -c < "$OUT_FILE" | tr -d ' ')"

echo "Respaldo OK"
echo "  archivo: $OUT_FILE"
echo "  bytes:   $SIZE"
echo "  segundos: $((END - START))"
echo "$OUT_FILE"
