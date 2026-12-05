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

SSL_CERTIFICATE="${SSL_CERTIFICATE:-/etc/nginx/certs/tls.crt}"
SSL_CERTIFICATE_KEY="${SSL_CERTIFICATE_KEY:-/etc/nginx/certs/tls.key}"

if [ ! -f "$SSL_CERTIFICATE" ] || [ ! -f "$SSL_CERTIFICATE_KEY" ]; then
	FALLBACK_CERT_DIR="/var/lib/nginx/certs"
	mkdir -p "$FALLBACK_CERT_DIR"
	SSL_CERTIFICATE="$FALLBACK_CERT_DIR/tls.crt"
	SSL_CERTIFICATE_KEY="$FALLBACK_CERT_DIR/tls.key"

	if [ ! -f "$SSL_CERTIFICATE" ] || [ ! -f "$SSL_CERTIFICATE_KEY" ]; then
		echo "No SSL certificate mounted; generating a temporary self-signed certificate."
		openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
			-keyout "$SSL_CERTIFICATE_KEY" \
			-out "$SSL_CERTIFICATE" \
			-subj "/CN=localhost" >/dev/null 2>&1
	fi
fi

cp /etc/nginx/nginx.conf /tmp/nginx.conf
sed -i "s|__SSL_CERTIFICATE__|$SSL_CERTIFICATE|g" /tmp/nginx.conf
sed -i "s|__SSL_CERTIFICATE_KEY__|$SSL_CERTIFICATE_KEY|g" /tmp/nginx.conf

nginx -t -c /tmp/nginx.conf

sed -i 's|command=/usr/sbin/nginx -g .*|command=/usr/sbin/nginx -c /tmp/nginx.conf -g "daemon off;"|' \
	/etc/supervisor/conf.d/supervisord.conf

echo "Starting supervisord..."
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf