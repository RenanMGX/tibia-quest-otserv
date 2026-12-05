#!/usr/bin/env sh

set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
root_dir=$(CDPATH= cd -- "$script_dir/.." && pwd)

cd "$root_dir"

if [ ! -f .env ]; then
    echo "[ERRO] Arquivo .env nao encontrado." >&2
    exit 1
fi

if ! command -v git-lfs >/dev/null 2>&1 && ! git lfs version >/dev/null 2>&1; then
    echo "[ERRO] Git LFS nao esta instalado nesta VPS." >&2
    exit 1
fi

echo "[DEPLOY] Baixando objetos Git LFS..."
git lfs pull

map_name=$(sed -n 's/^GAME_MAP_NAME=//p' .env | tr -d '\r' | tail -n 1)
if [ -z "$map_name" ]; then
    map_name=map1
fi

map_file="server/data/world/${map_name}.otbm"
if [ ! -f "$map_file" ]; then
    echo "[ERRO] Mapa nao encontrado: ${map_file}" >&2
    exit 1
fi

if sed -n '1p' "$map_file" | grep -q '^version https://git-lfs.github.com/spec/v1$'; then
    echo "[ERRO] ${map_file} ainda contem apenas o ponteiro Git LFS." >&2
    echo "[ERRO] Execute 'git lfs install' e 'git lfs pull' na VPS." >&2
    exit 1
fi

echo "[DEPLOY] Mapa validado: ${map_file}"

echo "[DEPLOY] Reconstruindo e iniciando banco e servidor de jogo..."
sh ./scripts/docker-compose.sh up --build -d otserver-db otserver-game

container_map="/opt/otserver/data/world/${map_name}.otbm"
if ! sh ./scripts/docker-compose.sh exec -T otserver-game test -f "$container_map"; then
    echo "[ERRO] O container nao encontrou o mapa em ${container_map}." >&2
    sh ./scripts/docker-compose.sh logs --tail=100 otserver-game
    exit 1
fi

echo "[OK] Mapa montado no container: ${container_map}"
sh ./scripts/docker-compose.sh logs --tail=100 otserver-game
