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

SEO_BASE_URL="${GAME_URL:-http://localhost}"
SEO_BASE_URL="${SEO_BASE_URL%/}"

cat > /var/www/html/robots.txt <<EOF
User-agent: *
Allow: /
Disallow: /admin_panel/
Disallow: /cache/
Disallow: /config/
Disallow: /system/
Sitemap: ${SEO_BASE_URL}/sitemap.xml
EOF

cat > /var/www/html/sitemap.xml <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url><loc>${SEO_BASE_URL}/</loc><changefreq>daily</changefreq><priority>1.0</priority></url>
  <url><loc>${SEO_BASE_URL}/?subtopic=latestnews</loc><changefreq>daily</changefreq><priority>0.9</priority></url>
  <url><loc>${SEO_BASE_URL}/?subtopic=createaccount</loc><changefreq>monthly</changefreq><priority>0.8</priority></url>
  <url><loc>${SEO_BASE_URL}/?subtopic=downloads</loc><changefreq>weekly</changefreq><priority>0.8</priority></url>
  <url><loc>${SEO_BASE_URL}/?subtopic=serverinfo</loc><changefreq>weekly</changefreq><priority>0.8</priority></url>
  <url><loc>${SEO_BASE_URL}/?subtopic=whoisonline</loc><changefreq>always</changefreq><priority>0.7</priority></url>
  <url><loc>${SEO_BASE_URL}/?subtopic=highscores</loc><changefreq>hourly</changefreq><priority>0.7</priority></url>
  <url><loc>${SEO_BASE_URL}/?subtopic=guilds</loc><changefreq>daily</changefreq><priority>0.6</priority></url>
  <url><loc>${SEO_BASE_URL}/?subtopic=houses</loc><changefreq>daily</changefreq><priority>0.6</priority></url>
  <url><loc>${SEO_BASE_URL}/?subtopic=killstatistics</loc><changefreq>daily</changefreq><priority>0.6</priority></url>
  <url><loc>${SEO_BASE_URL}/?subtopic=donate</loc><changefreq>monthly</changefreq><priority>0.6</priority></url>
  <url><loc>${SEO_BASE_URL}/?subtopic=forum</loc><changefreq>daily</changefreq><priority>0.6</priority></url>
  <url><loc>${SEO_BASE_URL}/?subtopic=tibiarules</loc><changefreq>monthly</changefreq><priority>0.5</priority></url>
</urlset>
EOF

case "${GOOGLE_SITE_VERIFICATION:-}" in
	google*.html)
		echo "google-site-verification: ${GOOGLE_SITE_VERIFICATION}" > "/var/www/html/${GOOGLE_SITE_VERIFICATION}"
		;;
esac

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