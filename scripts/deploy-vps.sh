#!/usr/bin/env sh

set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
root_dir=$(CDPATH= cd -- "$script_dir/.." && pwd)

cd "$root_dir"

echo "[DEPLOY] Atualizando o repositorio..."
git pull --ff-only

if [ ! -f .env ]; then
    echo "[ERRO] Arquivo .env nao encontrado." >&2
    exit 1
fi

if ! git lfs version >/dev/null 2>&1; then
    echo "[DEPLOY] Git LFS nao encontrado. Instalando..."

    if [ "$(id -u)" -ne 0 ]; then
        echo "[ERRO] Execute o deploy como root ou instale Git LFS manualmente." >&2
        exit 1
    fi

    if command -v apt-get >/dev/null 2>&1; then
        apt-get update
        apt-get install -y git-lfs
    elif command -v dnf >/dev/null 2>&1; then
        dnf install -y git-lfs
    elif command -v yum >/dev/null 2>&1; then
        yum install -y git-lfs
    elif command -v pacman >/dev/null 2>&1; then
        pacman -Sy --noconfirm git-lfs
    else
        echo "[ERRO] Sistema sem gerenciador suportado para instalar Git LFS." >&2
        exit 1
    fi

    if ! git lfs version >/dev/null 2>&1; then
        echo "[ERRO] Git LFS nao ficou disponivel apos a instalacao." >&2
        exit 1
    fi
fi

git lfs install

echo "[DEPLOY] Baixando objetos Git LFS..."
git lfs pull

echo "[DEPLOY] Verificando integridade dos objetos Git LFS..."
git lfs fsck

echo "[DEPLOY] Validando todos os arquivos Git LFS..."
git lfs ls-files --name-only | while IFS= read -r lfs_file; do
    if [ -z "$lfs_file" ]; then
        continue
    fi
    if [ ! -f "$lfs_file" ]; then
        echo "[ERRO] Arquivo Git LFS nao encontrado: ${lfs_file}" >&2
        exit 1
    fi
    if sed -n '1p' "$lfs_file" | grep -q '^version https://git-lfs.github.com/spec/v1$'; then
        echo "[ERRO] ${lfs_file} ainda contem apenas o ponteiro Git LFS." >&2
        exit 1
    fi
done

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

if command -v python3 >/dev/null 2>&1; then
    echo "[DEPLOY] Validando sincronizacao Cliente <-> Servidor <-> Site..."
    python3 -B scripts/validate_client_server_sync.py
fi

traefik_mode=$(sh ./scripts/docker-compose.sh --traefik-mode)
security_enabled=$(sh ./scripts/docker-compose.sh --security-enabled)
echo "[DEPLOY] Modo Traefik ativo: ${traefik_mode} | Security Shield: ${security_enabled}"

echo "[DEPLOY] Iniciando banco e cliente existentes..."
sh ./scripts/docker-compose.sh up -d otserver-db otserver-client

echo "[DEPLOY] Reconstruindo web, servidor de jogo e worker..."
deploy_services="otserver-game otserver-payment-worker otserver-web"
if [ "$security_enabled" = "true" ]; then
    deploy_services="${deploy_services} otserver-security"
fi
sh ./scripts/docker-compose.sh up --build -d --remove-orphans $deploy_services

if [ "$traefik_mode" = "bundled" ]; then
    echo "[DEPLOY] Iniciando Traefik proprio (TRAEFIK_MODE=bundled)..."
    sh ./scripts/docker-compose.sh up -d otserver-traefik
fi

container_map="/opt/otserver/data/world/${map_name}.otbm"
if ! sh ./scripts/docker-compose.sh exec -T otserver-game test -f "$container_map"; then
    echo "[ERRO] O container nao encontrou o mapa em ${container_map}." >&2
    sh ./scripts/docker-compose.sh logs --tail=100 otserver-game
    exit 1
fi

echo "[OK] Mapa montado no container: ${container_map}"
sh ./scripts/docker-compose.sh logs --tail=100 otserver-game
