#!/bin/sh
set -eu

echo "Esperando PostgreSQL en ${DB_HOST:-db}:${DB_PORT:-5432}..."
python - <<'PY'
import os, time, sys
import psycopg2

host = os.environ.get("DB_HOST", "db")
port = os.environ.get("DB_PORT", "5432")
name = os.environ.get("DB_NAME", "reservas")
user = os.environ.get("DB_USER", "postgres")
password = os.environ.get("DB_PASSWORD", "postgres")

for attempt in range(60):
    try:
        psycopg2.connect(
            dbname=name, user=user, password=password, host=host, port=port
        ).close()
        print("PostgreSQL disponible.")
        sys.exit(0)
    except Exception as exc:
        print(f"intento {attempt + 1}/60: {exc}")
        time.sleep(1)

print("PostgreSQL no respondió a tiempo.", file=sys.stderr)
sys.exit(1)
PY

if [ "${RUN_MIGRATE:-true}" = "true" ]; then
  echo "Aplicando migraciones..."
  python manage.py migrate --noinput
fi

if [ "${RUN_COLLECTSTATIC:-true}" = "true" ]; then
  echo "Recolectando estáticos..."
  python manage.py collectstatic --noinput
fi

exec "$@"
