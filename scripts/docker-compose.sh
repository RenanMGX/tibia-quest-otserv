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

security_raw="${SECURITY_ENABLED:-$(read_env_var SECURITY_ENABLED)}"
security_raw=$(printf '%s' "$security_raw" | tr '[:upper:]' '[:lower:]')
case "$security_raw" in
    true|1|yes|on)
        security_enabled="true"
        ;;
    ""|false|0|no|off)
        security_enabled="false"
        ;;
    *)
        echo "[ERRO] SECURITY_ENABLED invalido no .env: '${security_raw}'. Valores aceitos: true, false." >&2
        exit 1
        ;;
esac

security_game_raw="${SECURITY_PROTECT_GAME:-$(read_env_var SECURITY_PROTECT_GAME)}"
security_game_raw=$(printf '%s' "$security_game_raw" | tr '[:upper:]' '[:lower:]')
case "$security_game_raw" in
    true|1|yes|on)
        security_protect_game="true"
        ;;
    ""|false|0|no|off)
        security_protect_game="false"
        ;;
    *)
        echo "[ERRO] SECURITY_PROTECT_GAME invalido no .env: '${security_game_raw}'. Valores aceitos: true, false." >&2
        exit 1
        ;;
esac

if [ "${1:-}" = "--traefik-mode" ]; then
    printf '%s\n' "$traefik_mode"
    exit 0
fi

if [ "${1:-}" = "--security-enabled" ]; then
    printf '%s\n' "$security_enabled"
    exit 0
fi

traefik_ext_net="${TRAEFIK_EXTERNAL_NETWORK:-$(read_env_var TRAEFIK_EXTERNAL_NETWORK)}"
traefik_ext_net_lc=$(printf '%s' "$traefik_ext_net" | tr '[:upper:]' '[:lower:]')

compose_file_2=""
compose_file_3=""
compose_file_4=""

if [ "$security_enabled" = "true" ]; then
    compose_file_2="docker/compose/docker-compose.security.yml"
    if [ "$security_protect_game" = "true" ]; then
        compose_file_4="docker/compose/docker-compose.security.game.yml"
    else
        compose_file_4="docker/compose/docker-compose.game-ports.yml"
    fi
    case "$traefik_mode" in
        disabled)
            compose_file_3="docker/compose/docker-compose.security.direct.yml"
            ;;
        bundled)
            compose_file_3="docker/compose/docker-compose.security.traefik.bundled.yml"
            ;;
        external)
            case "$traefik_ext_net_lc" in
                ""|host|none)
                    compose_file_3="docker/compose/docker-compose.security.traefik.external-host.yml"
                    ;;
                *)
                    compose_file_3="docker/compose/docker-compose.security.traefik.external.yml"
                    ;;
            esac
            ;;
        *)
            echo "[ERRO] TRAEFIK_MODE invalido no .env: '${traefik_mode}'. Valores aceitos: disabled, bundled, external." >&2
            exit 1
            ;;
    esac
else
    case "$traefik_mode" in
        disabled)
            compose_file_2="docker-compose.override.yml"
            ;;
        bundled)
            compose_file_2="docker/compose/docker-compose.game-ports.yml"
            compose_file_3="docker/compose/docker-compose.traefik.bundled.yml"
            ;;
        external)
            compose_file_2="docker/compose/docker-compose.game-ports.yml"
            case "$traefik_ext_net_lc" in
                ""|host|none)
                    compose_file_3="docker/compose/docker-compose.traefik.external-host.yml"
                    ;;
                *)
                    compose_file_3="docker/compose/docker-compose.traefik.external.yml"
                    ;;
            esac
            ;;
        *)
            echo "[ERRO] TRAEFIK_MODE invalido no .env: '${traefik_mode}'. Valores aceitos: disabled, bundled, external." >&2
            exit 1
            ;;
    esac
fi

if command -v docker >/dev/null 2>&1; then
    if docker compose version >/dev/null 2>&1; then
        if [ -n "$compose_file_4" ]; then
            exec docker compose -f docker-compose.yml -f "$compose_file_2" -f "$compose_file_3" -f "$compose_file_4" "$@"
        elif [ -n "$compose_file_3" ]; then
            exec docker compose -f docker-compose.yml -f "$compose_file_2" -f "$compose_file_3" "$@"
        else
            exec docker compose -f docker-compose.yml -f "$compose_file_2" "$@"
        fi
    fi
fi

if command -v docker-compose >/dev/null 2>&1; then
    if [ -n "$compose_file_4" ]; then
        exec docker-compose -f docker-compose.yml -f "$compose_file_2" -f "$compose_file_3" -f "$compose_file_4" "$@"
    elif [ -n "$compose_file_3" ]; then
        exec docker-compose -f docker-compose.yml -f "$compose_file_2" -f "$compose_file_3" "$@"
    else
        exec docker-compose -f docker-compose.yml -f "$compose_file_2" "$@"
    fi
fi

echo "[ERRO] Docker Compose nao encontrado. Instale o Docker Compose V2 ('docker compose') ou V1 ('docker-compose')." >&2
exit 1
