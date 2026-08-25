#!/usr/bin/env sh
# Rollback a una imagen ya publicada (sin rebuild).
# Uso:
#   IMAGE_REF=ghcr.io/org/app:sha-abc ENVIRONMENT=production ./scripts/rollback.sh

set -eu

IMAGE_REF="${IMAGE_REF:?IMAGE_REF requerido (tag previo en el registry)}"
ENVIRONMENT="${ENVIRONMENT:-production}"
export IMAGE_REF ENVIRONMENT
export DEPLOY_MODE="${DEPLOY_MODE:-simulate}"

echo "== Rollback ${ENVIRONMENT} -> ${IMAGE_REF} =="
exec "$(dirname "$0")/deploy.sh"
