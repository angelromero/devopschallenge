#!/usr/bin/env sh
# Despliegue simulado / real por SSH.
#
# Variables:
#   DEPLOY_MODE=simulate|ssh   (default: simulate)
#   IMAGE_REF=ghcr.io/org/app:tag
#   ENVIRONMENT=staging|production
#   SSH_HOST, SSH_USER, SSH_KEY_PATH  (solo si DEPLOY_MODE=ssh)
#
# En modo simulate imprime el plan exacto que se ejecutaría.
# Así el pipeline es evaluable sin infraestructura propia.

set -eu

DEPLOY_MODE="${DEPLOY_MODE:-simulate}"
IMAGE_REF="${IMAGE_REF:?IMAGE_REF requerido}"
ENVIRONMENT="${ENVIRONMENT:-staging}"
CONTAINER_NAME="${CONTAINER_NAME:-reservas-${ENVIRONMENT}}"

echo "== Despliegue ${ENVIRONMENT} =="
echo "Imagen: ${IMAGE_REF}"
echo "Modo:   ${DEPLOY_MODE}"

run_remote() {
  cmd="$1"
  if [ "$DEPLOY_MODE" = "ssh" ]; then
    SSH_HOST="${SSH_HOST:?SSH_HOST requerido}"
    SSH_USER="${SSH_USER:-deploy}"
    SSH_KEY_PATH="${SSH_KEY_PATH:?SSH_KEY_PATH requerido}"
    ssh -i "$SSH_KEY_PATH" \
      -o StrictHostKeyChecking=yes \
      "${SSH_USER}@${SSH_HOST}" "$cmd"
  else
    echo "[simulate] $cmd"
  fi
}

# Guardamos el tag actual para rollback documental.
run_remote "docker inspect --format='{{.Config.Image}}' ${CONTAINER_NAME} > /tmp/${CONTAINER_NAME}.prev 2>/dev/null || true"

run_remote "docker pull ${IMAGE_REF}"
run_remote "docker stop ${CONTAINER_NAME} 2>/dev/null || true"
run_remote "docker rm ${CONTAINER_NAME} 2>/dev/null || true"
run_remote "docker run -d --name ${CONTAINER_NAME} --restart unless-stopped \
  --env-file /etc/reservas/${ENVIRONMENT}.env \
  -p 127.0.0.1:8000:8000 \
  ${IMAGE_REF}"

# Migraciones: el entrypoint las aplica al arrancar (RUN_MIGRATE=true).
# Si fallan, el contenedor no queda healthy y se puede hacer rollback.

echo "Despliegue ${ENVIRONMENT} listo (o simulado)."
