#!/bin/sh
set -e

echo "Starting OTServer Web Service..."
echo "Waiting for MySQL connection..."

max_attempts=30
attempt=0
while [ "$attempt" -lt "$max_attempts" ]; do
	if nc -z "$MYSQL_HOST" "$MYSQL_PORT" 2>/dev/null; then
		break
	fi
	attempt=$((attempt + 1))
	sleep 2
done

if [ "$attempt" -eq "$max_attempts" ]; then
	echo "ERROR: Could not connect to MySQL after $max_attempts attempts"
	exit 1
fi

php /setup_sample_account.php

echo "Starting supervisord..."
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf