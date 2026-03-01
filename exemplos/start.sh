#!/usr/bin/env bash
set -euo pipefail

NETWORK_NAME="laranet"

log() {
  echo "==> $1"
}

# Verifica se a network existe (Engine API: /networks/<name>)
if ! docker network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
  log "Criando network: $NETWORK_NAME"
  docker network create "$NETWORK_NAME"
else
  log "Network já existe: $NETWORK_NAME"
fi

build_and_run() {
  local dir="$1"

  log "Build: $dir"
  (cd "$dir" && chmod +x build.sh run.sh && ./build.sh)

  log "Run: $dir"
  (cd "$dir" && ./run.sh)
}

# Serviços
for service in laravel nginx; do
  build_and_run "$service"
done

log "Containers ativos:"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"