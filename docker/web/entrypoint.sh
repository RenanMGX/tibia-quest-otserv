#!/bin/sh
set -e

echo "Starting PHP-FPM and Nginx..."

# Wait for database to be ready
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
echo "Website Configuration:"
echo "MySQL Host: ${MYSQL_HOST}:${MYSQL_PORT}"
echo "MySQL Database: ${MYSQL_DATABASE}"
echo "========================================"

# Start PHP-FPM in background
echo "Starting PHP-FPM..."
php-fpm -D

# Start Nginx in foreground
echo "Starting Nginx..."
nginx -g "daemon off;"
