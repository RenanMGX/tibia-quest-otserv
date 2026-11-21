#!/bin/bash
set -e

echo "Starting OTServer Game Server..."

OTSERVER_PATH="/opt/otserver"
CONFIG_FILE="${OTSERVER_PATH}/config.lua"
CONFIG_TEMPLATE="${OTSERVER_PATH}/config.template.lua"

# Generate config.lua from environment variables if template exists
if [ -f "${CONFIG_TEMPLATE}" ]; then
    echo "Generating config.lua from template..."
    envsubst < "${CONFIG_TEMPLATE}" > "${CONFIG_FILE}"
    echo "Config generated at ${CONFIG_FILE}"
elif [ ! -f "${CONFIG_FILE}" ]; then
    echo "ERROR: Neither config.lua nor config.template.lua found!"
    exit 1
fi

# Wait for MySQL to be ready
echo "Waiting for MySQL connection..."
max_attempts=30
attempt=0
while [ $attempt -lt $max_attempts ]; do
    if nc -z "${MYSQL_HOST}" "${MYSQL_PORT}" 2>/dev/null; then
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
echo "Game Ports: Login=${GAME_LOGIN_PORT}, Protocol=${GAME_PROTOCOL_PORT}"
echo "========================================"

# Start the server
exec "$@"
