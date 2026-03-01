#!/usr/bin/env bash
set -euo pipefail

COMPOSE="docker compose"
PROJECT_NAME="node-stack"
DB_CONTAINER="db"

timestamp() { date +"%Y-%m-%d %H:%M:%S"; }
log() { echo "$(timestamp) [INFO] $*"; }

log "Subindo stack..."

$COMPOSE -p "$PROJECT_NAME" up -d --build

log "Aguardando MySQL ficar healthy..."

while true; do
  STATUS=$(docker inspect \
    --format='{{.State.Health.Status}}' \
    "${PROJECT_NAME}-${DB_CONTAINER}-1" 2>/dev/null || echo "starting")

  if [[ "$STATUS" == "healthy" ]]; then
    log "MySQL está healthy."
    break
  fi

  if [[ "$STATUS" == "unhealthy" ]]; then
    log "MySQL ficou unhealthy."
    exit 1
  fi

  sleep 2
done

log "Containers ativos:"
$COMPOSE -p "$PROJECT_NAME" ps

log "Aplicação disponível em: http://localhost:3000"
log "Start finalizado."
