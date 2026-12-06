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

read_env_var() {
    var_name="$1"
    sed -n "s/^[[:space:]]*${var_name}[[:space:]]*=[[:space:]]*//p" .env \
        | tr -d '\r' \
        | tail -n 1 \
        | sed -e 's/[[:space:]]*#.*$//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e 's/^"//' -e 's/"$//' -e "s/^'//" -e "s/'$//"
}

traefik_mode="${TRAEFIK_MODE:-$(read_env_var TRAEFIK_MODE)}"
traefik_mode=$(printf '%s' "$traefik_mode" | tr '[:upper:]' '[:lower:]')
if [ -z "$traefik_mode" ]; then
    traefik_mode="disabled"
fi

case "$traefik_mode" in
    disabled)
        compose_override_file="docker-compose.override.yml"
        ;;
    bundled)
        compose_override_file="docker-compose.traefik.bundled.yml"
        ;;
    external)
        traefik_ext_net="${TRAEFIK_EXTERNAL_NETWORK:-$(read_env_var TRAEFIK_EXTERNAL_NETWORK)}"
        traefik_ext_net_lc=$(printf '%s' "$traefik_ext_net" | tr '[:upper:]' '[:lower:]')
        case "$traefik_ext_net_lc" in
            ""|host|none)
                compose_override_file="docker-compose.traefik.external-host.yml"
                ;;
            *)
                compose_override_file="docker-compose.traefik.external.yml"
                ;;
        esac
        ;;
    *)
        echo "[ERRO] TRAEFIK_MODE invalido no .env: '${traefik_mode}'. Valores aceitos: disabled, bundled, external." >&2
        exit 1
        ;;
esac

if [ "${1:-}" = "--traefik-mode" ]; then
    printf '%s\n' "$traefik_mode"
    exit 0
fi

if command -v docker >/dev/null 2>&1; then
    if docker compose version >/dev/null 2>&1; then
        exec docker compose -f docker-compose.yml -f "$compose_override_file" "$@"
    fi
elif command -v docker-compose >/dev/null 2>&1; then
    exec docker-compose -f docker-compose.yml -f "$compose_override_file" "$@"
fi

if command -v docker-compose >/dev/null 2>&1; then
    exec docker-compose -f docker-compose.yml -f "$compose_override_file" "$@"
fi

echo "[ERRO] Docker Compose nao encontrado. Instale o Docker Compose V2 ('docker compose') ou V1 ('docker-compose')." >&2
exit 1
