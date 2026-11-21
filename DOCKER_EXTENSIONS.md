# Docker Compose Extension Examples

Este arquivo contém exemplos de como estender o setup do Docker Compose.

## Adicionar um container de Redis (Cache)

```yaml
# Adicione ao docker-compose.yml em 'services:':

  otserver-cache:
    image: redis:7-alpine
    container_name: otserver-cache
    ports:
      - "6379:6379"
    volumes:
      - otserver-redis-data:/data
    networks:
      - otserver-net
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5

# Adicione em 'volumes:':
  otserver-redis-data:
    driver: local
```

## Adicionar um container de PhpMyAdmin (UI de Banco)

```yaml
# Adicione ao docker-compose.yml em 'services:':

  otserver-phpmyadmin:
    image: phpmyadmin:latest
    container_name: otserver-phpmyadmin
    depends_on:
      - otserver-db
    environment:
      PMA_HOST: otserver-db
      PMA_USER: root
      PMA_PASSWORD: ${MYSQL_ROOT_PASSWORD}
      PMA_PORT: 3306
    ports:
      - "8080:80"
    networks:
      - otserver-net
    restart: unless-stopped
```

Acesse: http://localhost:8080

## Adicionar um container de Monitoramento (Prometheus)

```yaml
# Crie arquivo docker/prometheus/prometheus.yml:

global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: 'docker'
    static_configs:
      - targets: ['localhost:9323']

# Adicione ao docker-compose.yml em 'services:':

  otserver-prometheus:
    image: prom/prometheus:latest
    container_name: otserver-prometheus
    volumes:
      - ./docker/prometheus/prometheus.yml:/etc/prometheus/prometheus.yml:ro
      - otserver-prometheus-data:/prometheus
    ports:
      - "9090:9090"
    command:
      - '--config.file=/etc/prometheus/prometheus.yml'
    networks:
      - otserver-net
    restart: unless-stopped

# Adicione em 'volumes:':
  otserver-prometheus-data:
    driver: local
```

## Adicionar um container de Logging (ELK Stack)

```yaml
# Para Elasticsearch, Logstash, Kibana (versão simplificada)

  otserver-elasticsearch:
    image: docker.elastic.co/elasticsearch/elasticsearch:7.17.0
    container_name: otserver-elasticsearch
    environment:
      discovery.type: single-node
      xpack.security.enabled: "false"
    ports:
      - "9200:9200"
    volumes:
      - otserver-elasticsearch-data:/usr/share/elasticsearch/data
    networks:
      - otserver-net
    restart: unless-stopped

  otserver-kibana:
    image: docker.elastic.co/kibana/kibana:7.17.0
    container_name: otserver-kibana
    depends_on:
      - otserver-elasticsearch
    ports:
      - "5601:5601"
    networks:
      - otserver-net
    restart: unless-stopped
```

## Multi-Stage Build Avançado (Dockerfile.game)

```dockerfile
# Estágio 1: Build
FROM ubuntu:22.04 as builder

RUN apt-get update && apt-get install -y \
    build-essential cmake libboost-all-dev \
    libgmp-dev libxml2-dev libmysqlclient-dev \
    lua5.1 liblua5.1-0-dev libpugixml-dev

COPY sources /tmp/otserver-src
WORKDIR /tmp/otserver-src
RUN mkdir -p build && cd build && \
    cmake -DCMAKE_BUILD_TYPE=Release .. && \
    cmake --build . --target tfs -j $(nproc)

# Estágio 2: Runtime (imagem menor)
FROM ubuntu:22.04

RUN apt-get update && apt-get install -y \
    libmysqlclient21 lua5.1 libpugixml1v5 && \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /tmp/otserver-src/build/tfs /opt/otserver/forgottenserver

WORKDIR /opt/otserver
ENTRYPOINT ["./forgottenserver"]
```

## CI/CD com GitHub Actions

```yaml
# .github/workflows/docker-build.yml

name: Build Docker Images

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  build:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v2
      
      - name: Validate docker-compose
        run: docker-compose config
      
      - name: Build images
        run: docker-compose build --no-cache
      
      - name: Start services
        run: docker-compose up -d
      
      - name: Wait for services
        run: sleep 15
      
      - name: Health check
        run: |
          docker-compose exec -T otserver-db mysqladmin ping || exit 1
          docker-compose exec -T otserver-web curl -f http://localhost/ || exit 1
      
      - name: Cleanup
        run: docker-compose down
```

## Variáveis de Ambiente Avançadas

```bash
# .env.production
COMPOSE_PROJECT_NAME=otserver-prod

# Database
MYSQL_ROOT_PASSWORD=super_senha_segura_123!@#
MYSQL_USER=otserver_user
MYSQL_PASSWORD=outra_senha_123!@#
MYSQL_DATABASE=otserv_prod

# Game Server
GAME_IP=0.0.0.0
GAME_LOGIN_PORT=7171
GAME_PROTOCOL_PORT=7172
GAME_STATUS_PORT=7171
GAME_CAST_PORT=7173
GAME_MAX_PLAYERS=5000
GAME_MOTD=Bem vindo ao servidor em produção!
GAME_SERVER_NAME=forgotten-prod
GAME_WORLD_TYPE=pvp-enforced

# Website
WEB_PORT=80
WEB_PORT_SSL=443

# Performance
MYSQL_MAX_CONNECTIONS=1000
PHP_MEMORY_LIMIT=512M
```

## Volumes Persistentes Avançados

```yaml
# docker-compose.yml - seção volumes expandida

volumes:
  otserver-db-data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /data/otserver/mysql
      
  otserver-game-logs:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /data/otserver/logs
      
  otserver-web-logs:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /data/otserver/web-logs
```

## Backup Automatizado

```bash
#!/bin/bash
# docker/backup.sh

BACKUP_DIR="/backups/otserver"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)

mkdir -p $BACKUP_DIR

docker-compose exec -T otserver-db mysqldump \
  -u root -p"$MYSQL_ROOT_PASSWORD" \
  --all-databases > "$BACKUP_DIR/otserver-$TIMESTAMP.sql"

tar -czf "$BACKUP_DIR/otserver-files-$TIMESTAMP.tar.gz" \
  server/ web_site/

echo "Backup completed: $BACKUP_DIR"

# Cron para backup diário:
# 0 2 * * * cd /caminho/otserver && bash docker/backup.sh
```

## Load Balancing com Nginx Reverso

```yaml
# Adicione um container de reverse proxy

  otserver-proxy:
    image: nginx:alpine
    container_name: otserver-proxy
    ports:
      - "443:443"
      - "7171:7171"
      - "7172:7172"
    volumes:
      - ./docker/nginx-proxy.conf:/etc/nginx/nginx.conf:ro
      - ./docker/certs:/etc/nginx/certs:ro
    depends_on:
      - otserver-web
      - otserver-game
    networks:
      - otserver-net
    restart: unless-stopped
```

## Secrets Management (Docker Swarm)

```yaml
# docker-compose-swarm.yml

version: '3.8'

secrets:
  mysql_password:
    external: true
  mysql_root_password:
    external: true

services:
  otserver-db:
    image: mysql:8.0
    secrets:
      - mysql_password
      - mysql_root_password
    environment:
      MYSQL_ROOT_PASSWORD_FILE: /run/secrets/mysql_root_password
      MYSQL_PASSWORD_FILE: /run/secrets/mysql_password
```

---

Para usar estes exemplos, descomente ou adicione ao `docker-compose.yml` conforme necessário.
