#!/usr/bin/env sh
set -eu

# =============================================================================
# OTServer Security Shield (Modo Watchdog + Escudo Adaptativo)
# - Operacao NORMAL: zero atrito para jogadores e carregamento do site;
#   assets estaticos passam sem rate limit; download do client tem banda ampla.
# - Operacao UNDER_ATTACK: ativada automaticamente pelo guardian.py quando
#   detecta ataque confirmado (flood HTTP, flood de downloads ou botnet).
# =============================================================================

# Limites de seguranca em modo NORMAL (muito folgados para nunca atrapalhar humanos)
SECURITY_HTTP_RATE_LIMIT="${SECURITY_HTTP_RATE_LIMIT:-120r/s}"
SECURITY_HTTP_RATE_BURST="${SECURITY_HTTP_RATE_BURST:-200}"
SECURITY_PHP_RATE_LIMIT="${SECURITY_PHP_RATE_LIMIT:-40r/s}"
SECURITY_PHP_RATE_BURST="${SECURITY_PHP_RATE_BURST:-80}"
SECURITY_HTTP_CONN_PER_IP="${SECURITY_HTTP_CONN_PER_IP:-150}"
SECURITY_MAX_BODY_SIZE="${SECURITY_MAX_BODY_SIZE:-50m}"

# Limites em modo UNDER_ATTACK (ativados automaticamente pelo Watchdog)
SECURITY_ATTACK_HTTP_RATE_LIMIT="${SECURITY_ATTACK_HTTP_RATE_LIMIT:-20r/s}"
SECURITY_ATTACK_HTTP_RATE_BURST="${SECURITY_ATTACK_HTTP_RATE_BURST:-40}"
SECURITY_ATTACK_PHP_RATE_LIMIT="${SECURITY_ATTACK_PHP_RATE_LIMIT:-8r/s}"
SECURITY_ATTACK_PHP_RATE_BURST="${SECURITY_ATTACK_PHP_RATE_BURST:-15}"
SECURITY_ATTACK_HTTP_CONN_PER_IP="${SECURITY_ATTACK_HTTP_CONN_PER_IP:-25}"

# Protecao do Download do Client (/download/client.zip)
# Limita banda para evitar bufferbloat na placa de rede da VPS (que geraria lag/jitter no jogo)
SECURITY_CLIENT_DOWNLOAD_RATE="${SECURITY_CLIENT_DOWNLOAD_RATE:-2m}"
SECURITY_CLIENT_DOWNLOAD_RATE_AFTER="${SECURITY_CLIENT_DOWNLOAD_RATE_AFTER:-512k}"
SECURITY_CLIENT_DOWNLOAD_CONN_PER_IP="${SECURITY_CLIENT_DOWNLOAD_CONN_PER_IP:-2}"
SECURITY_CLIENT_DOWNLOAD_CONN_TOTAL="${SECURITY_CLIENT_DOWNLOAD_CONN_TOTAL:-10}"
SECURITY_CLIENT_DOWNLOAD_REQ_LIMIT="${SECURITY_CLIENT_DOWNLOAD_REQ_LIMIT:-10r/m}"

# Download em modo UNDER_ATTACK (economiza banda maxima para manter o jogo liso)
SECURITY_ATTACK_CLIENT_DOWNLOAD_RATE="${SECURITY_ATTACK_CLIENT_DOWNLOAD_RATE:-512k}"
SECURITY_ATTACK_CLIENT_DOWNLOAD_CONN_PER_IP="${SECURITY_ATTACK_CLIENT_DOWNLOAD_CONN_PER_IP:-1}"
SECURITY_ATTACK_CLIENT_DOWNLOAD_CONN_TOTAL="${SECURITY_ATTACK_CLIENT_DOWNLOAD_CONN_TOTAL:-5}"

# Por padrao false: jogadores conectam 100% direto no otserver-game (0 hops, 0 lag)
SECURITY_PROTECT_GAME="${SECURITY_PROTECT_GAME:-false}"
GAME_LOGIN_PORT="${GAME_LOGIN_PORT:-7171}"
GAME_PROTOCOL_PORT="${GAME_PROTOCOL_PORT:-7172}"
GAME_STATUS_PORT="${GAME_STATUS_PORT:-7171}"
GAME_CAST_PORT="${GAME_CAST_PORT:-7173}"

SECURITY_GAME_LOGIN_CONN_PER_IP="${SECURITY_GAME_LOGIN_CONN_PER_IP:-20}"
SECURITY_GAME_PROTOCOL_CONN_PER_IP="${SECURITY_GAME_PROTOCOL_CONN_PER_IP:-25}"
SECURITY_GAME_CAST_CONN_PER_IP="${SECURITY_GAME_CAST_CONN_PER_IP:-20}"
SECURITY_GAME_UPLOAD_RATE="${SECURITY_GAME_UPLOAD_RATE:-0}"
SECURITY_GAME_DOWNLOAD_RATE="${SECURITY_GAME_DOWNLOAD_RATE:-0}"

# Real IP / Proxy reverso (Traefik, Cloudflare, etc.)
SECURITY_TRUSTED_PROXIES="${SECURITY_TRUSTED_PROXIES:-127.0.0.1/32,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16}"
SECURITY_REAL_IP_HEADER="${SECURITY_REAL_IP_HEADER:-X-Forwarded-For}"

# Certificados SSL (usados quando TRAEFIK_MODE=disabled e HTTPS direto no shield)
SSL_CERTIFICATE="${SSL_CERTIFICATE:-/etc/nginx/certs/tls.crt}"
SSL_CERTIFICATE_KEY="${SSL_CERTIFICATE_KEY:-/etc/nginx/certs/tls.key}"

mkdir -p /etc/nginx/conf.d /etc/nginx/stream.d /var/lib/otserver-security /var/log/nginx

# Garante arquivos dinamicos antes do nginx -t
[ -f /etc/nginx/conf.d/blacklist-http.conf ] || printf '# Blacklist HTTP\n' > /etc/nginx/conf.d/blacklist-http.conf
[ -f /etc/nginx/stream.d/blacklist-stream.conf ] || printf '# Blacklist Stream\n' > /etc/nginx/stream.d/blacklist-stream.conf

# Inicializa perfis em modo NORMAL (o guardian.py alterna dinamicamente se houver ataque)
cat > /etc/nginx/conf.d/mode-general.conf <<EOF
limit_conn http_conn_ip ${SECURITY_HTTP_CONN_PER_IP};
limit_req zone=http_general_normal burst=${SECURITY_HTTP_RATE_BURST} nodelay;
EOF

cat > /etc/nginx/conf.d/mode-php.conf <<EOF
limit_conn http_conn_ip ${SECURITY_HTTP_CONN_PER_IP};
limit_req zone=http_php_normal burst=${SECURITY_PHP_RATE_BURST} nodelay;
EOF

cat > /etc/nginx/conf.d/mode-download.conf <<EOF
limit_conn client_dl_ip ${SECURITY_CLIENT_DOWNLOAD_CONN_PER_IP};
limit_conn client_dl_global ${SECURITY_CLIENT_DOWNLOAD_CONN_TOTAL};
limit_req zone=client_dl_req burst=5 nodelay;
limit_rate_after ${SECURITY_CLIENT_DOWNLOAD_RATE_AFTER};
limit_rate ${SECURITY_CLIENT_DOWNLOAD_RATE};
EOF

touch /var/log/nginx/security_watchdog.log /var/log/nginx/security_error.log

# Gera certificado autoassinado de fallback se nao houver certificado montado
if [ ! -f "$SSL_CERTIFICATE" ] || [ ! -f "$SSL_CERTIFICATE_KEY" ]; then
    SSL_CERTIFICATE="/tmp/security-selfsigned.crt"
    SSL_CERTIFICATE_KEY="/tmp/security-selfsigned.key"
    if [ ! -f "$SSL_CERTIFICATE" ] || [ ! -f "$SSL_CERTIFICATE_KEY" ]; then
        echo "[SECURITY] Certificado SSL nao encontrado; gerando certificado autoassinado temporario..."
        openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
            -keyout "$SSL_CERTIFICATE_KEY" \
            -out "$SSL_CERTIFICATE" \
            -subj "/CN=otserver-security" >/dev/null 2>&1
    fi
fi

# Monta diretivas set_real_ip_from
REAL_IP_DIRECTIVES=""
OLD_IFS="$IFS"
IFS=","
for cidr in $SECURITY_TRUSTED_PROXIES; do
    cidr_trimmed=$(printf '%s' "$cidr" | tr -d '[:space:]')
    if [ -n "$cidr_trimmed" ]; then
        REAL_IP_DIRECTIVES="${REAL_IP_DIRECTIVES}    set_real_ip_from ${cidr_trimmed};
"
    fi
done
IFS="$OLD_IFS"

# Bloco extra de status port apenas se diferente das demais portas
STATUS_STREAM_BLOCK=""
if [ "$GAME_STATUS_PORT" != "$GAME_LOGIN_PORT" ] && [ "$GAME_STATUS_PORT" != "$GAME_PROTOCOL_PORT" ] && [ "$GAME_STATUS_PORT" != "$GAME_CAST_PORT" ]; then
    STATUS_STREAM_BLOCK="
    server {
        listen ${GAME_STATUS_PORT};
        limit_conn game_login_ip ${SECURITY_GAME_LOGIN_CONN_PER_IP};
        proxy_connect_timeout 5s;
        proxy_timeout 15s;
        proxy_upload_rate ${SECURITY_GAME_UPLOAD_RATE};
        proxy_download_rate ${SECURITY_GAME_DOWNLOAD_RATE};
        set \$game_status_upstream otserver-game:${GAME_STATUS_PORT};
        proxy_pass \$game_status_upstream;
    }"
fi

STREAM_CONFIG_BLOCK=""
case "$(printf '%s' "$SECURITY_PROTECT_GAME" | tr '[:upper:]' '[:lower:]')" in
    true|1|yes|on)
        STREAM_CONFIG_BLOCK="
stream {
    resolver 127.0.0.11 valid=10s ipv6=off;

    tcp_nodelay on;
    proxy_socket_keepalive on;
    proxy_buffer_size 16k;

    limit_conn_zone \$binary_remote_addr zone=game_login_ip:10m;
    limit_conn_zone \$binary_remote_addr zone=game_protocol_ip:10m;
    limit_conn_zone \$binary_remote_addr zone=game_cast_ip:10m;

    include /etc/nginx/stream.d/blacklist-stream.conf;

    server {
        listen ${GAME_LOGIN_PORT};
        limit_conn game_login_ip ${SECURITY_GAME_LOGIN_CONN_PER_IP};
        proxy_connect_timeout 5s;
        proxy_timeout 60s;
        proxy_upload_rate ${SECURITY_GAME_UPLOAD_RATE};
        proxy_download_rate ${SECURITY_GAME_DOWNLOAD_RATE};
        set \$game_login_upstream otserver-game:${GAME_LOGIN_PORT};
        proxy_pass \$game_login_upstream;
    }

    server {
        listen ${GAME_PROTOCOL_PORT};
        limit_conn game_protocol_ip ${SECURITY_GAME_PROTOCOL_CONN_PER_IP};
        proxy_connect_timeout 5s;
        proxy_timeout 1800s;
        proxy_upload_rate ${SECURITY_GAME_UPLOAD_RATE};
        proxy_download_rate ${SECURITY_GAME_DOWNLOAD_RATE};
        set \$game_protocol_upstream otserver-game:${GAME_PROTOCOL_PORT};
        proxy_pass \$game_protocol_upstream;
    }

    server {
        listen ${GAME_CAST_PORT};
        limit_conn game_cast_ip ${SECURITY_GAME_CAST_CONN_PER_IP};
        proxy_connect_timeout 5s;
        proxy_timeout 1800s;
        proxy_upload_rate ${SECURITY_GAME_UPLOAD_RATE};
        proxy_download_rate ${SECURITY_GAME_DOWNLOAD_RATE};
        set \$game_cast_upstream otserver-game:${GAME_CAST_PORT};
        proxy_pass \$game_cast_upstream;
    }${STATUS_STREAM_BLOCK}
}"
        ;;
esac

cat > /etc/nginx/nginx.conf <<EOF
user nginx;
worker_processes auto;
worker_rlimit_nofile 65535;
pid /var/run/nginx.pid;

error_log /dev/stderr warn;
error_log /var/log/nginx/security_error.log warn;

events {
    worker_connections 4096;
    multi_accept on;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    server_tokens off;
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    reset_timedout_connection on;

    # Timeouts equilibrados (protegem contra Slowloris sem derrubar usuarios lentos)
    client_body_timeout 20s;
    client_header_timeout 15s;
    send_timeout 60s;
    keepalive_timeout 65s;
    keepalive_requests 1000;
    client_max_body_size ${SECURITY_MAX_BODY_SIZE};
    client_header_buffer_size 8k;
    large_client_header_buffers 4 16k;

    # Buffers folgados para respostas PHP/cookies do site
    proxy_buffer_size 16k;
    proxy_buffers 8 32k;
    proxy_busy_buffers_size 64k;

    # Extracao do IP real atras de Traefik / Cloudflare / Proxy
${REAL_IP_DIRECTIVES}    real_ip_header ${SECURITY_REAL_IP_HEADER};
    real_ip_recursive on;

    # Resolucao dinamica do DNS interno do Docker
    resolver 127.0.0.11 valid=10s ipv6=off;

    # Classificacao de trafego para o Watchdog (ignora assets estaticos normais)
    map \$uri \$otsec_kind {
        ~*^/download/client\.zip\$                                                     download;
        ~*\.(jpg|jpeg|png|gif|webp|avif|ico|css|js|woff|woff2|ttf|eot|otf|svg|map)\$  static;
        ~*\.php\$                                                                      php;
        default                                                                        page;
    }

    map "\$otsec_kind:\$status" \$otsec_loggable {
        ~^static:2  0;
        ~^static:3  0;
        default     1;
    }

    map \$http_x_forwarded_proto \$otsec_forwarded_proto {
        default \$scheme;
        ~.+     \$http_x_forwarded_proto;
    }

    log_format main '\$remote_addr - [\$time_local] "\$request" '
                    '\$status \$body_bytes_sent "\$http_user_agent"';
    log_format watchdog '\$remote_addr \$status \$otsec_kind';

    access_log /dev/stdout main;
    access_log /var/log/nginx/security_watchdog.log watchdog if=\$otsec_loggable;

    # Zonas de Rate Limit (modo NORMAL e modo UNDER_ATTACK)
    limit_req_zone \$binary_remote_addr zone=http_general_normal:20m rate=${SECURITY_HTTP_RATE_LIMIT};
    limit_req_zone \$binary_remote_addr zone=http_php_normal:20m rate=${SECURITY_PHP_RATE_LIMIT};
    limit_req_zone \$binary_remote_addr zone=http_general_attack:20m rate=${SECURITY_ATTACK_HTTP_RATE_LIMIT};
    limit_req_zone \$binary_remote_addr zone=http_php_attack:20m rate=${SECURITY_ATTACK_PHP_RATE_LIMIT};
    limit_req_zone \$binary_remote_addr zone=client_dl_req:10m rate=${SECURITY_CLIENT_DOWNLOAD_REQ_LIMIT};

    limit_conn_zone \$binary_remote_addr zone=http_conn_ip:20m;
    limit_conn_zone \$binary_remote_addr zone=client_dl_ip:10m;
    limit_conn_zone \$server_name zone=client_dl_global:1m;

    limit_req_status 429;
    limit_conn_status 429;

    # Blacklist gerenciada pelo Security Watchdog
    include /etc/nginx/conf.d/blacklist-http.conf;

    # Servidor HTTP (porta 80)
    server {
        listen 80 default_server;
        listen [::]:80 default_server;
        server_name _;

        add_header X-Frame-Options "SAMEORIGIN" always;
        add_header X-Content-Type-Options "nosniff" always;
        add_header Referrer-Policy "strict-origin-when-cross-origin" always;

        location = /security-health {
            access_log off;
            default_type text/plain;
            return 200 "healthy\n";
        }

        location = /health {
            access_log off;
            set \$web_upstream http://otserver-web:80;
            proxy_pass \$web_upstream;
            proxy_set_header Host \$http_host;
        }

        # Assets estaticos (imagens, sprites, CSS, JS, fontes) passam livres para
        # carregar o site instantaneamente sem falsos positivos de rate limit.
        location ~* \.(jpg|jpeg|png|gif|webp|avif|ico|css|js|woff|woff2|ttf|eot|otf|svg|map)\$ {
            set \$web_upstream http://otserver-web:80;
            proxy_pass \$web_upstream;
            proxy_http_version 1.1;
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$otsec_forwarded_proto;
            proxy_connect_timeout 10s;
            proxy_read_timeout 30s;
        }

        # Regras WAF de alta confianca
        include /etc/nginx/security/waf.conf;

        # Protecao dedicada para download do Client (/download/client.zip)
        location = /download/client.zip {
            include /etc/nginx/conf.d/mode-download.conf;

            proxy_buffering off;
            proxy_request_buffering off;
            proxy_connect_timeout 10s;
            proxy_read_timeout 600s;
            send_timeout 600s;

            set \$client_upstream http://otserver-client:80;
            proxy_pass \$client_upstream/client.zip;
            proxy_http_version 1.1;
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$otsec_forwarded_proto;
            proxy_hide_header Server;
            add_header Cache-Control "public, max-age=86400" always;
        }

        location = /play {
            return 301 /play/;
        }

        location ^~ /play/ {
            set \$client_upstream http://otserver-client:80;
            proxy_pass \$client_upstream;
            proxy_http_version 1.1;
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$otsec_forwarded_proto;
            proxy_hide_header Server;
            proxy_connect_timeout 10s;
            proxy_read_timeout 600s;
        }

        location ^~ /ws/ {
            set \$client_upstream http://otserver-client:80;
            proxy_pass \$client_upstream;
            proxy_http_version 1.1;
            proxy_set_header Upgrade \$http_upgrade;
            proxy_set_header Connection "upgrade";
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$otsec_forwarded_proto;
            proxy_buffering off;
            proxy_request_buffering off;
            proxy_read_timeout 3600s;
            proxy_send_timeout 3600s;
        }

        # Paginas PHP dinamicas (limite adaptativo: folgado no normal, rigido sob ataque)
        location ~ \.php\$ {
            include /etc/nginx/conf.d/mode-php.conf;

            set \$web_upstream http://otserver-web:80;
            proxy_pass \$web_upstream;
            proxy_http_version 1.1;
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$otsec_forwarded_proto;
            proxy_connect_timeout 10s;
            proxy_read_timeout 60s;
        }

        # Demais rotas do website
        location / {
            include /etc/nginx/conf.d/mode-general.conf;

            set \$web_upstream http://otserver-web:80;
            proxy_pass \$web_upstream;
            proxy_http_version 1.1;
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$otsec_forwarded_proto;
            proxy_connect_timeout 10s;
            proxy_read_timeout 60s;
        }
    }

    # Servidor HTTPS (porta 443 - usado quando TRAEFIK_MODE=disabled)
    server {
        listen 443 ssl default_server;
        listen [::]:443 ssl default_server;
        server_name _;

        ssl_certificate ${SSL_CERTIFICATE};
        ssl_certificate_key ${SSL_CERTIFICATE_KEY};
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers HIGH:!aNULL:!MD5;
        ssl_prefer_server_ciphers on;
        ssl_session_cache shared:SSL:10m;
        ssl_session_timeout 10m;

        add_header X-Frame-Options "SAMEORIGIN" always;
        add_header X-Content-Type-Options "nosniff" always;
        add_header Referrer-Policy "strict-origin-when-cross-origin" always;

        location = /security-health {
            access_log off;
            default_type text/plain;
            return 200 "healthy\n";
        }

        location = /health {
            access_log off;
            set \$web_upstream http://otserver-web:80;
            proxy_pass \$web_upstream;
            proxy_set_header Host \$http_host;
        }

        location ~* \.(jpg|jpeg|png|gif|webp|avif|ico|css|js|woff|woff2|ttf|eot|otf|svg|map)\$ {
            set \$web_upstream http://otserver-web:80;
            proxy_pass \$web_upstream;
            proxy_http_version 1.1;
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto https;
            proxy_connect_timeout 10s;
            proxy_read_timeout 30s;
        }

        include /etc/nginx/security/waf.conf;

        location = /download/client.zip {
            include /etc/nginx/conf.d/mode-download.conf;

            proxy_buffering off;
            proxy_request_buffering off;
            proxy_connect_timeout 10s;
            proxy_read_timeout 600s;
            send_timeout 600s;

            set \$client_upstream http://otserver-client:80;
            proxy_pass \$client_upstream/client.zip;
            proxy_http_version 1.1;
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto https;
            proxy_hide_header Server;
            add_header Cache-Control "public, max-age=86400" always;
        }

        location = /play {
            return 301 /play/;
        }

        location ^~ /play/ {
            set \$client_upstream http://otserver-client:80;
            proxy_pass \$client_upstream;
            proxy_http_version 1.1;
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto https;
            proxy_hide_header Server;
            proxy_connect_timeout 10s;
            proxy_read_timeout 600s;
        }

        location ^~ /ws/ {
            set \$client_upstream http://otserver-client:80;
            proxy_pass \$client_upstream;
            proxy_http_version 1.1;
            proxy_set_header Upgrade \$http_upgrade;
            proxy_set_header Connection "upgrade";
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto https;
            proxy_buffering off;
            proxy_request_buffering off;
            proxy_read_timeout 3600s;
            proxy_send_timeout 3600s;
        }

        location ~ \.php\$ {
            include /etc/nginx/conf.d/mode-php.conf;

            set \$web_upstream http://otserver-web:80;
            proxy_pass \$web_upstream;
            proxy_http_version 1.1;
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto https;
            proxy_connect_timeout 10s;
            proxy_read_timeout 60s;
        }

        location / {
            include /etc/nginx/conf.d/mode-general.conf;

            set \$web_upstream http://otserver-web:80;
            proxy_pass \$web_upstream;
            proxy_http_version 1.1;
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto https;
            proxy_connect_timeout 10s;
            proxy_read_timeout 60s;
        }
    }
}${STREAM_CONFIG_BLOCK}
EOF

echo "[SECURITY] Validando configuracao do Nginx..."
nginx -t

echo "[SECURITY] Iniciando OTServer Security Watchdog em background..."
python3 /usr/local/bin/otserver-guardian.py daemon &
GUARDIAN_PID=$!

cleanup() {
    echo "[SECURITY] Encerrando servicos de seguranca..."
    kill -TERM "$GUARDIAN_PID" 2>/dev/null || true
    nginx -s quit 2>/dev/null || true
    wait "$GUARDIAN_PID" 2>/dev/null || true
}
trap cleanup INT TERM

echo "[SECURITY] OTServer Security Watchdog ativo (modo NORMAL - zero atrito; escala automaticamente sob ataque)."
exec nginx -g 'daemon off;'
