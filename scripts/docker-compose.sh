#!/usr/bin/env sh

set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
root_dir=$(CDPATH= cd -- "$script_dir/.." && pwd)

cd "$root_dir"

export COMPOSE_DOCKER_CLI_BUILD=1
export DOCKER_BUILDKIT=1
if [ -t 1 ]; then
	export BUILDKIT_PROGRESS=tty
	export COMPOSE_PROGRESS=tty
else
	export BUILDKIT_PROGRESS=plain
	export COMPOSE_PROGRESS=plain
fi

if [ ! -f .env ]; then
    echo "[ERRO] Arquivo .env nao encontrado. Execute 'make env-init' primeiro." >&2
    exit 1
fi

if command -v docker >/dev/null 2>&1; then
    if docker compose version >/dev/null 2>&1; then
        exec docker compose "$@"
    fi
elif command -v docker-compose >/dev/null 2>&1; then
    exec docker-compose "$@"
fi

if command -v docker-compose >/dev/null 2>&1; then
    exec docker-compose "$@"
fi

echo "[ERRO] Docker Compose nao encontrado. Instale o Docker Compose V2 ('docker compose') ou V1 ('docker-compose')." >&2
exit 1
