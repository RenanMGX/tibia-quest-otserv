#!/bin/bash

# OTServer Database Backup Script
# Usage: ./backup-db.sh [output-dir]

set -e

BACKUP_DIR="${1:-.}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/otserver_backup_${TIMESTAMP}.sql"

echo "=========================================="
echo "OTServer Database Backup Script"
echo "=========================================="
echo "Timestamp: ${TIMESTAMP}"
echo "Output: ${BACKUP_FILE}"
echo ""

# Check if docker-compose is running
if ! docker ps | grep -q otserver-db; then
    echo "ERROR: otserver-db container is not running!"
    echo "Start it with: docker-compose up -d"
    exit 1
fi

# Load environment variables from .env
if [ -f .env ]; then
    export $(cat .env | grep -v '#' | xargs)
else
    echo "ERROR: .env file not found!"
    exit 1
fi

# Verify required environment variables
if [ -z "$MYSQL_USER" ] || [ -z "$MYSQL_PASSWORD" ] || [ -z "$MYSQL_DATABASE" ]; then
    echo "ERROR: Missing environment variables in .env"
    exit 1
fi

# Create backup directory if it doesn't exist
mkdir -p "${BACKUP_DIR}"

echo "Starting backup..."
echo "Database: ${MYSQL_DATABASE}"
echo "User: ${MYSQL_USER}"
echo ""

# Execute backup
docker exec otserver-db mysqldump \
    -u"${MYSQL_USER}" \
    -p"${MYSQL_PASSWORD}" \
    --single-transaction \
    --quick \
    --lock-tables=false \
    "${MYSQL_DATABASE}" > "${BACKUP_FILE}"

if [ $? -eq 0 ]; then
    FILE_SIZE=$(du -h "${BACKUP_FILE}" | cut -f1)
    echo ""
    echo "✓ Backup completed successfully!"
    echo "File: ${BACKUP_FILE}"
    echo "Size: ${FILE_SIZE}"
    echo ""
    echo "To restore this backup later, run:"
    echo "  docker exec -i otserver-db mysql -u${MYSQL_USER} -p${MYSQL_PASSWORD} ${MYSQL_DATABASE} < ${BACKUP_FILE}"
    exit 0
else
    echo "✗ Backup failed!"
    rm -f "${BACKUP_FILE}"
    exit 1
fi
