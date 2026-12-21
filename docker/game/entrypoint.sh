#!/bin/bash
set -e

echo "Starting OTServer Game Server..."

OTSERVER_PATH="/opt/otserver"

# Reload mounted .env if present so container restarts pick up updated values
if [ -f "${OTSERVER_PATH}/.env" ]; then
    echo "Loading environment overrides from ${OTSERVER_PATH}/.env..."
    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%$'\r'}"
        if [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]]; then
            continue
        fi
        if [[ "$line" =~ ^[[:space:]]*(export[[:space:]]+)?([A-Za-z_][A-Za-z0-9_]*)=(.*)$ ]]; then
            key="${BASH_REMATCH[2]}"
            val="${BASH_REMATCH[3]}"
            if [[ "$val" == \"*\" && ${#val} -ge 2 ]]; then
                val="${val:1:${#val}-2}"
            elif [[ "$val" == \'*\' && ${#val} -ge 2 ]]; then
                val="${val:1:${#val}-2}"
            fi
            export "${key}=${val}"
        fi
    done < "${OTSERVER_PATH}/.env"
fi

# Ensure container timezone matches PHP_TIMEZONE / TZ (with POSIX fallback if tzdata is absent)
export TZ="${TZ:-${PHP_TIMEZONE:-America/Sao_Paulo}}"
if [ ! -e "/usr/share/zoneinfo/${TZ}" ]; then
    case "${TZ}" in
        America/Sao_Paulo|America/Fortaleza|America/Recife|America/Bahia|America/Belem|America/Maceio|America/Araguaina|Brazil/East)
            export TZ="BRT3"
            ;;
    esac
fi

# Load versioned client app version from repository file (unless explicitly overridden in .env)
if [ -z "${GAME_CLIENT_APP_VERSION:-}" ] && [ -f "${OTSERVER_PATH}/client_version.txt" ]; then
    GAME_CLIENT_APP_VERSION="$(tr -d ' \t\r\n' < "${OTSERVER_PATH}/client_version.txt")"
    export GAME_CLIENT_APP_VERSION
fi
export GAME_CLIENT_APP_VERSION="${GAME_CLIENT_APP_VERSION:-1.0.0}"
export GAME_CLIENT_APP_VERSION_MIN="${GAME_CLIENT_APP_VERSION_MIN:-}"

# Wait for MySQL to accept authenticated queries
echo "Waiting for MySQL connection..."
max_attempts=60
attempt=0
while [ $attempt -lt $max_attempts ]; do
    if MYSQL_PWD="${MYSQL_PASSWORD}" mysql \
        --host="${MYSQL_HOST}" \
        --port="${MYSQL_PORT}" \
        --user="${MYSQL_USER}" \
        --database="${MYSQL_DATABASE}" \
        --execute="SELECT 1" >/dev/null 2>&1; then
        echo "MySQL is ready!"
        break
    fi
    attempt=$((attempt + 1))
    echo "Attempt $attempt/$max_attempts: Waiting for MySQL..."
    sleep 2
done

if [ $attempt -eq $max_attempts ]; then
    echo "ERROR: Could not connect to MySQL after $max_attempts attempts"
    exit 1
fi

# Display configuration info
echo "========================================"
echo "OTServer Configuration:"
echo "MySQL Host: ${MYSQL_HOST}:${MYSQL_PORT}"
echo "MySQL Database: ${MYSQL_DATABASE}"
echo "Game Server: ${GAME_SERVER_NAME}"
echo "World Type: ${GAME_WORLD_TYPE}"
echo "Max Players: ${GAME_MAX_PLAYERS}"
echo "Game Ports: Login=${GAME_LOGIN_PORT}, Protocol=${GAME_PROTOCOL_PORT}, Status=${GAME_STATUS_PORT}, Cast=${GAME_CAST_PORT}"
echo "========================================"

# Generate config.lua from template using envsubst
echo "Generating config.lua from template..."
envsubst < /opt/otserver/config.lua.template > /opt/otserver/config.lua

# Verify config file was generated
if [ ! -f /opt/otserver/config.lua ]; then
    echo "ERROR: Failed to generate config.lua"
    exit 1
fi

echo "config.lua generated successfully"

# Verify the configured map is present
MAP_FILE="${OTSERVER_PATH}/data/world/realmap.otbm"
if [ ! -f "${MAP_FILE}" ]; then
    echo "ERROR: Map file not found: ${MAP_FILE}"
    echo "Ensure the map is available in server/data/world and Git LFS objects were pulled."
    exit 1
fi

echo "Map file found: ${MAP_FILE}"

# Start the server
exec "$@"

