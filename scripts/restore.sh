#!/usr/bin/env sh
# Restaura un dump generado por scripts/backup.sh.
# Uso:
#   ./scripts/restore.sh backups/reservas_YYYYMMDDTHHMMSSZ.dump
#
# ADVERTENCIA: reemplaza el contenido de la base (drop/create schema público).

set -eu

if [ "${1:-}" = "" ]; then
  echo "Uso: $0 <archivo.dump>" >&2
  exit 1
fi

DUMP_FILE="$1"
if [ ! -f "$DUMP_FILE" ]; then
  echo "No existe: $DUMP_FILE" >&2
  exit 1
fi

ROOT_DIR="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"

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

echo "Restaurando $DUMP_FILE en base '$DB_NAME'..."
START="$(date +%s)"

$COMPOSE cp "$DUMP_FILE" db:/tmp/restore.dump

$COMPOSE exec -T -e PGPASSWORD="$DB_PASSWORD" db \
  pg_restore -U "$DB_USER" -d "$DB_NAME" --clean --if-exists --no-owner --no-acl /tmp/restore.dump

$COMPOSE exec -T db rm -f /tmp/restore.dump

END="$(date +%s)"
echo "Restauración OK en $((END - START)) segundos."
