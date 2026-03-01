#!/usr/bin/env bash
set -euo pipefail

NETWORK_NAME="laranet"

CONTAINERS=(
  nginx
  laravel
  hello-express
)

IMAGES=(
  daniel/laravel-local:prod
  daniel/nginx-local:prod
  daniel/hello-express:prod
)

timestamp() {
  date +"%Y-%m-%d %H:%M:%S"
}

log() {
  local level="$1"
  shift
  echo "$(timestamp) [$level] $*"
}

# --------------------------------------------------
# STOP containers em execução
# --------------------------------------------------
log INFO "Verificando containers em execução..."

RUNNING=$(docker ps -q)

if [ -n "$RUNNING" ]; then
  log INFO "Parando containers ativos..."
  docker stop $RUNNING | while read -r c; do
    log INFO "Container parado: $c"
  done
else
  log INFO "Nenhum container em execução."
fi

# --------------------------------------------------
# REMOVE containers declarados
# --------------------------------------------------
for c in "${CONTAINERS[@]}"; do
  if docker ps -a --format '{{.Names}}' | grep -q "^${c}$"; then
    log INFO "Removendo container: $c"
    docker rm -f "$c" >/dev/null
    log INFO "Container removido: $c"
  else
    log WARN "Container não existe: $c"
  fi
done

# --------------------------------------------------
# REMOVE imagens
# --------------------------------------------------
for img in "${IMAGES[@]}"; do
  if docker image inspect "$img" >/dev/null 2>&1; then
    log INFO "Removendo imagem: $img"
    docker rmi "$img" >/dev/null
    log INFO "Imagem removida: $img"
  else
    log WARN "Imagem não existe: $img"
  fi
done

# --------------------------------------------------
# REMOVE network
# --------------------------------------------------
if docker network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
  log INFO "Removendo network: $NETWORK_NAME"
  docker network rm "$NETWORK_NAME" >/dev/null
  log INFO "Network removida: $NETWORK_NAME"
else
  log WARN "Network não existe: $NETWORK_NAME"
fi

log INFO "Processo finalizado com sucesso."