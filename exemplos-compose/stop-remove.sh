#!/usr/bin/env bash
set -euo pipefail

COMPOSE="docker compose"
PROJECT_NAME="node-stack"

timestamp() { date +"%Y-%m-%d %H:%M:%S"; }
log() { echo "$(timestamp) [INFO] $*"; }

log "Parando stack..."

$COMPOSE -p "$PROJECT_NAME" down -v --remove-orphans

log "Removendo imagens buildadas do projeto..."

APP_IMAGE=$($COMPOSE -p "$PROJECT_NAME" images -q app 2>/dev/null || true)

if [[ -n "${APP_IMAGE:-}" ]]; then
  docker rmi "$APP_IMAGE" >/dev/null 2>&1 || true
  log "Imagem do app removida."
fi

log "Verificando volume mysql_data..."

if docker volume inspect ${PROJECT_NAME}_mysql_data >/dev/null 2>&1; then
  docker volume rm ${PROJECT_NAME}_mysql_data >/dev/null 2>&1
  log "Volume mysql_data removido."
fi

log "Stop e limpeza finalizados."
