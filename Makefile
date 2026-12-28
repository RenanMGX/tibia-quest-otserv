.PHONY: help env env-init env-update traefik-detect lfs-pull deploy-vps prune-docker prune-images prune-cache prune-system prune-all build build-fast build-up up run down restart stop start \
	stop-game start-game restart-game build-game build-client reload-webclient build-web build-security build-db build-web-fast build-web-fast-nocache \
	logs logs-game logs-web logs-client logs-webclient logs-webclient-follow logs-db logs-pma logs-traefik logs-security security-status security-ban security-unban status ps ps-detailed shell-game shell-web shell-db shell-pma \
	validate test init db-migrate db-backup db-restore db-reset clean clean-volumes destroy \
	network-inspect network-create config version info quickstart dev-web dev-web-nocache dev-restart-web

# Color output
RESET = \033[0m
GREEN = \033[32m
YELLOW = \033[33m
RED = \033[31m
BLUE = \033[34m

# Variables
COMPOSE = sh ./scripts/docker-compose.sh
PROJECT_NAME = otserver
DOCKER_NETWORK = otserver-net

help: ## Show this help message
	@echo "$(BLUE)OTServer Docker Compose Makefile$(RESET)"
	@echo "$(BLUE)=================================$(RESET)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "$(GREEN)%-20s$(RESET) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(YELLOW)Usage Examples:$(RESET)"
	@echo "  make build        - Build all docker images"
	@echo "  make build-up     - Build and start all services"
	@echo "  make build-client     - Build/restart only the client download image"
	@echo "  make reload-webclient - Fast rebuild/reload only the browser client (otserver-client)"
	@echo "  make up           - Start all services"
	@echo "  make run          - Start all services (live web updates)"
	@echo "  make down         - Stop all services"
	@echo "  make restart      - Restart all services"
	@echo "  make stop-game    - Stop only the game server"
	@echo "  make start-game   - Start only the game server"
	@echo "  make restart-game - Restart only the game server"
	@echo "  make logs         - Show logs from all services"
	@echo "  make status       - Show services status"
	@echo "  make build-web-fast        - Fast build for website changes"
	@echo "  make build-web-fast-nocache - Fastest build for website changes (no cache)"
	@echo ""

# Docker Compose Commands
build-up: ## Build docker images using cache and start services
	@set -e; \
	TRAEFIK_MODE=$$($(COMPOSE) --traefik-mode); \
	SECURITY_ENABLED=$$($(COMPOSE) --security-enabled); \
	echo "$(GREEN)Building and starting OTServer services (TRAEFIK_MODE=$$TRAEFIK_MODE, SECURITY_ENABLED=$$SECURITY_ENABLED)...$(RESET)"; \
	echo "$(BLUE)Using Docker cache for unchanged layers$(RESET)"; \
	echo "$(GREEN)Starting OTServer services...$(RESET)"; \
	$(COMPOSE) up -d otserver-db; \
	SERVICES="otserver-client otserver-game otserver-payment-worker otserver-web otserver-phpmyadmin"; \
	if [ "$$SECURITY_ENABLED" = "true" ]; then \
		SERVICES="$$SERVICES otserver-security"; \
	fi; \
	$(COMPOSE) up --build -d --remove-orphans $$SERVICES; \
	if [ "$$TRAEFIK_MODE" = "bundled" ]; then \
		echo "$(GREEN)Starting bundled Traefik proxy...$(RESET)"; \
		$(COMPOSE) up -d otserver-traefik; \
	fi
	@echo "$(GREEN)✓ Services started$(RESET)"
	@$(MAKE) prune-images
	@$(MAKE) status

up: ## Start all services (docker-compose up -d)
	@set -e; \
	TRAEFIK_MODE=$$($(COMPOSE) --traefik-mode); \
	SECURITY_ENABLED=$$($(COMPOSE) --security-enabled); \
	echo "$(GREEN)Starting OTServer services (TRAEFIK_MODE=$$TRAEFIK_MODE, SECURITY_ENABLED=$$SECURITY_ENABLED)...$(RESET)"; \
	$(COMPOSE) up -d --remove-orphans
	@echo "$(GREEN)✓ Services started$(RESET)"
	@$(MAKE) status

run: up ## Start all services with live web file updates
	@echo "$(BLUE)Website live directory: ./web_site -> /var/www/html$(RESET)"
	@echo "$(BLUE)Edit PHP, HTML, CSS or JS and refresh the browser$(RESET)"

down: ## Stop all services (docker-compose down)
	@echo "$(YELLOW)Stopping OTServer services...$(RESET)"
	$(COMPOSE) down --remove-orphans
	@echo "$(GREEN)✓ Services stopped$(RESET)"

stop: ## Stop services without removing containers
	@echo "$(YELLOW)Stopping services...$(RESET)"
	$(COMPOSE) stop
	@echo "$(GREEN)✓ Services stopped$(RESET)"

start: ## Start stopped services
	@echo "$(GREEN)Starting services...$(RESET)"
	$(COMPOSE) start
	@echo "$(GREEN)✓ Services started$(RESET)"

restart: ## Restart all services
	@echo "$(YELLOW)Restarting services...$(RESET)"
	$(COMPOSE) restart
	@echo "$(GREEN)✓ Services restarted$(RESET)"

stop-game: ## Stop only the game server
	@echo "$(YELLOW)Stopping game server...$(RESET)"
	$(COMPOSE) stop otserver-game
	@echo "$(GREEN)✓ Game server stopped$(RESET)"

start-game: ## Start only the game server
	@echo "$(GREEN)Starting game server...$(RESET)"
	$(COMPOSE) start otserver-game
	@echo "$(GREEN)✓ Game server started$(RESET)"

restart-game: ## Restart only the game server
	@echo "$(YELLOW)Restarting game server...$(RESET)"
	$(COMPOSE) restart otserver-game
	@echo "$(GREEN)✓ Game server restarted$(RESET)"

# Build Commands
prune-images: ## Remove dangling images and stopped containers without deleting build cache
	@echo "$(YELLOW)Removing dangling Docker images and stopped containers...$(RESET)"
	docker container prune -f
	docker image prune -f
	docker network prune -f
	@echo "$(GREEN)✓ Dangling images removed; build cache preserved$(RESET)"

prune-docker: ## Remove unused Docker resources and build cache (destructive cache cleanup)
	@echo "$(YELLOW)Removing unused Docker resources...$(RESET)"
	docker container prune -f
	docker image prune -a -f
	docker network prune -f
	docker builder prune -a -f
	@echo "$(GREEN)✓ Unused Docker resources removed; volumes preserved$(RESET)"

prune-cache: ## Remove unused Docker build cache
	@echo "$(YELLOW)Removing unused Docker build cache...$(RESET)"
	docker builder prune -f
	@echo "$(GREEN)✓ Unused build cache removed$(RESET)"

prune-system: ## Remove stopped containers, unused networks, unused images (-a) and build cache
	@echo "$(YELLOW)Running full Docker system prune (-a)...$(RESET)"
	docker system prune -a -f
	@echo "$(GREEN)✓ Unused containers, networks, images and build cache removed; volumes preserved$(RESET)"

prune-all: ## Remove all unused Docker resources including volumes (asks for confirmation)
	@echo "$(RED)WARNING: This will run 'docker system prune -a --volumes' and remove all unused volumes!$(RESET)"
	@echo "$(RED)Volumes may contain persistent application data.$(RESET)"
	@printf "Are you sure? [y/N] "; \
	read -r REPLY; \
	case "$$REPLY" in \
		[yY]|[yY][eE][sS]) ;; \
		*) echo "$(YELLOW)Cancelled$(RESET)"; exit 0 ;; \
	esac
	@echo "$(YELLOW)Running Docker system prune (-a --volumes)...$(RESET)"
	docker system prune -a --volumes -f
	@echo "$(GREEN)✓ All unused Docker resources and volumes removed$(RESET)"

build: ## Build all docker images using cache
	@echo "$(GREEN)Building docker images...$(RESET)"
	$(COMPOSE) build
	@$(MAKE) prune-images
	@echo "$(GREEN)✓ Images built using Docker cache$(RESET)"

build-fast: ## Build docker images using cache
	@echo "$(GREEN)Building docker images (fast)...$(RESET)"
	$(COMPOSE) build
	@$(MAKE) prune-images
	@echo "$(GREEN)✓ Images built and Docker cache preserved$(RESET)"

build-web-fast: ## Build only website image using cache (faster development)
	@echo "$(GREEN)Building website image (fast)...$(RESET)"
	$(COMPOSE) build otserver-web
	@$(MAKE) prune-images
	@echo "$(GREEN)✓ Website image built and Docker cache preserved$(RESET)"
	@echo "$(GREEN)Restarting website service...$(RESET)"
	$(COMPOSE) up -d otserver-web
	@echo "$(GREEN)✓ Website service restarted$(RESET)"

build-web-fast-nocache: ## Build only website image without cache (fastest for development)
	@echo "$(GREEN)Building website image (no cache)...$(RESET)"
	$(COMPOSE) build --no-cache otserver-web
	@$(MAKE) prune-images
	@echo "$(GREEN)✓ Website image built without cache$(RESET)"
	@echo "$(GREEN)Restarting website service...$(RESET)"
	$(COMPOSE) up -d otserver-web
	@echo "$(GREEN)✓ Website service restarted$(RESET)"

build-game: ## Build only game server image
	@echo "$(GREEN)Building game server image...$(RESET)"
	$(COMPOSE) build otserver-game
	@$(MAKE) prune-images
	@echo "$(GREEN)✓ Game server image built and Docker cache preserved$(RESET)"

build-client: ## Build only client download image
	@echo "$(GREEN)Building client download image...$(RESET)"
	$(COMPOSE) build otserver-client
	@$(MAKE) prune-images
	@echo "$(GREEN)Restarting client service...$(RESET)"
	$(COMPOSE) up -d otserver-client
	@echo "$(GREEN)✓ Client download service rebuilt and restarted$(RESET)"

reload-webclient: ## Fast rebuild and reload only the browser client (otserver-client)
	@echo "$(GREEN)Rebuilding and reloading browser client (otserver-client)...$(RESET)"
	$(COMPOSE) up -d --build --no-deps otserver-client
	@echo "$(GREEN)✓ Browser client updated and reloaded$(RESET)"

build-web: ## Build only website image
	@echo "$(GREEN)Building website image...$(RESET)"
	$(COMPOSE) build otserver-web
	@$(MAKE) prune-images
	@echo "$(GREEN)✓ Website image built and Docker cache preserved$(RESET)"

build-security: ## Build and restart only the security shield container (SECURITY_ENABLED=true)
	@echo "$(GREEN)Building security shield image...$(RESET)"
	$(COMPOSE) build otserver-security
	@$(MAKE) prune-images
	@echo "$(GREEN)Restarting security shield service...$(RESET)"
	$(COMPOSE) up -d otserver-security
	@echo "$(GREEN)✓ Security shield rebuilt and restarted$(RESET)"

build-db: ## Build only database image (pulls from Docker Hub)
	@echo "$(BLUE)MySQL image uses official Docker Hub image (no build needed)$(RESET)"

# Logs Commands
logs: ## Show logs from all services
	$(COMPOSE) logs -f

logs-game: ## Show game server logs
	$(COMPOSE) logs -f otserver-game

logs-web: ## Show website logs
	$(COMPOSE) logs -f otserver-web

logs-client: ## Show client container logs (Nginx + WebSocket + WebClient)
	$(COMPOSE) logs -f otserver-client

logs-webclient: ## Show clean WebClient debug/freeze/WebSocket logs (optional: LINES=200)
	$(COMPOSE) exec -T otserver-client sh -lc 'if [ -s /tmp/webclient-debug.log ]; then tail -n "$${LINES:-200}" /tmp/webclient-debug.log; else echo "Nenhum evento em /tmp/webclient-debug.log ainda."; fi'

logs-webclient-follow: ## Follow clean WebClient debug/freeze/WebSocket logs in real time
	$(COMPOSE) exec otserver-client sh -lc 'touch /tmp/webclient-debug.log && tail -n "$${LINES:-100}" -f /tmp/webclient-debug.log'

logs-db: ## Show database logs
	$(COMPOSE) logs -f otserver-db

logs-pma: ## Show phpMyAdmin logs
	$(COMPOSE) logs -f otserver-phpmyadmin

logs-traefik: ## Show bundled Traefik logs (TRAEFIK_MODE=bundled)
	$(COMPOSE) logs -f otserver-traefik

logs-security: ## Show security shield logs (SECURITY_ENABLED=true)
	$(COMPOSE) logs -f otserver-security

security-status: ## Show banned IPs and security shield status
	$(COMPOSE) exec otserver-security python3 /usr/local/bin/otserver-guardian.py status

security-ban: ## Manually ban an IP in the security shield (use: make security-ban IP=1.2.3.4 [TTL=3600])
	@if [ -z "$(IP)" ]; then \
		echo "$(RED)Error: specify IP with IP=x.x.x.x$(RESET)"; \
		exit 1; \
	fi
	$(COMPOSE) exec otserver-security python3 /usr/local/bin/otserver-guardian.py ban $(IP) $(TTL)

security-unban: ## Manually unban an IP in the security shield (use: make security-unban IP=1.2.3.4)
	@if [ -z "$(IP)" ]; then \
		echo "$(RED)Error: specify IP with IP=x.x.x.x$(RESET)"; \
		exit 1; \
	fi
	$(COMPOSE) exec otserver-security python3 /usr/local/bin/otserver-guardian.py unban $(IP)

# Status Commands
status: ps ## Show services status (alias for ps)

ps: ## List running containers
	@echo "$(BLUE)OTServer Services Status:$(RESET)"
	$(COMPOSE) ps

ps-detailed: ## Show detailed container info
	@echo "$(BLUE)Detailed Container Information:$(RESET)"
	docker ps -a --filter "label=com.docker.compose.project=$(PROJECT_NAME)"

# Shell Access
shell-game: ## Open bash shell in game server container
	$(COMPOSE) exec otserver-game bash

shell-web: ## Open bash shell in website container
	$(COMPOSE) exec otserver-web sh

shell-db: ## Open MySQL shell in database container
	$(COMPOSE) exec otserver-db sh -lc 'mysql -u root -p"$$MYSQL_ROOT_PASSWORD"'

shell-pma: ## Open bash shell in phpMyAdmin container
	$(COMPOSE) exec otserver-phpmyadmin bash

# Validation & Testing
validate: ## Validate docker-compose.yml and client/server/website sync
	@echo "$(GREEN)Validating docker-compose.yml...$(RESET)"
	$(COMPOSE) config > /dev/null && echo "$(GREEN)✓ Configuration is valid$(RESET)" || echo "$(RED)✗ Configuration has errors$(RESET)"
	@echo "$(GREEN)Validating Client <-> Server <-> Website sync...$(RESET)"
	@if command -v python3 >/dev/null 2>&1; then python3 -B scripts/validate_client_server_sync.py; else python -B scripts/validate_client_server_sync.py; fi

test: ## Run health checks on services
	@echo "$(GREEN)Running health checks...$(RESET)"
	@echo "$(BLUE)Checking database connection...$(RESET)"
	$(COMPOSE) exec -T otserver-db sh -lc 'mysqladmin ping -h localhost -uroot -p"$$MYSQL_ROOT_PASSWORD"' || echo "$(RED)Database health check failed$(RESET)"
	@echo "$(BLUE)Checking game server...$(RESET)"
	$(COMPOSE) exec -T otserver-game nc -zv localhost 7171 2>&1 || echo "$(YELLOW)Game server not ready yet$(RESET)"
	@echo "$(BLUE)Checking website...$(RESET)"
	$(COMPOSE) exec -T otserver-web curl -f http://localhost/index.php 2>/dev/null && echo "$(GREEN)✓ Website is responding$(RESET)" || echo "$(YELLOW)Website not ready yet$(RESET)"

# Database Commands
init: ## Initialize database with schema
	@echo "$(GREEN)Initializing database...$(RESET)"
	@if [ -f server/database_otserv.sql ]; then \
		echo "$(BLUE)Loading database schema...$(RESET)"; \
		$(COMPOSE) exec -T otserver-db sh -lc 'mysql -u root -p"$$MYSQL_ROOT_PASSWORD" otserv' < server/database_otserv.sql && echo "$(GREEN)✓ Database initialized$(RESET)"; \
	else \
		echo "$(RED)Error: database_otserv.sql not found$(RESET)"; \
	fi

db-migrate: ## Apply missing website tables without resetting database data
	@echo "$(GREEN)Applying website database migration...$(RESET)"
	@$(COMPOSE) exec -T otserver-db sh -lc 'mysql -u root -p"$$MYSQL_ROOT_PASSWORD" otserv' < sources/schema_website.sql
	@echo "$(GREEN)✓ Website database migration applied$(RESET)"

db-backup: ## Create database backup
	@echo "$(GREEN)Creating database backup...$(RESET)"
	mkdir -p backups
	$(COMPOSE) exec -T otserver-db sh -lc 'mysqldump -u root -p"$$MYSQL_ROOT_PASSWORD" --all-databases' > backups/otserver-backup-$$(date +%Y%m%d-%H%M%S).sql
	@echo "$(GREEN)✓ Backup created$(RESET)"

db-restore: ## Restore database from backup (use: make db-restore BACKUP=filename)
	@if [ -z "$(BACKUP)" ]; then \
		echo "$(RED)Error: Please specify backup file with BACKUP=filename$(RESET)"; \
		exit 1; \
	fi
	@echo "$(YELLOW)Restoring from $(BACKUP)...$(RESET)"
	$(COMPOSE) exec -T otserver-db sh -lc 'mysql -u root -p"$$MYSQL_ROOT_PASSWORD"' < backups/$(BACKUP)
	@echo "$(GREEN)✓ Restore completed$(RESET)"

db-reset: ## Force delete all MySQL data (asks for confirmation)
	@echo "$(RED)WARNING: This permanently deletes ./data/mysql_1171 and every database record!$(RESET)"
	@printf "Are you sure? [y/N] "; \
	read -r REPLY; \
	case "$$REPLY" in \
		[yY]|[yY][eE][sS]) ;; \
		*) echo "$(YELLOW)Cancelled$(RESET)"; exit 0 ;; \
	esac
	@echo "$(YELLOW)Stopping OTServer and deleting MySQL data...$(RESET)"
	$(COMPOSE) down
	@rm -rf ./data/mysql_1171
	@mkdir -p ./data/mysql_1171
	@echo "$(GREEN)✓ All MySQL data was deleted$(RESET)"
	@echo "$(BLUE)Run 'make up' to start OTServer with a fresh database$(RESET)"

# Cleanup Commands
clean: ## Remove stopped containers and unused images
	@echo "$(YELLOW)Cleaning up Docker resources...$(RESET)"
	docker system prune -a -f
	docker builder prune -a -f
	@echo "$(GREEN)✓ Cleanup completed$(RESET)"

clean-volumes: ## Remove all volumes (WARNING: deletes data!)
	@echo "$(RED)WARNING: This will delete all data in volumes!$(RESET)"
	@printf "Are you sure? [y/N] "; \
	read -r REPLY; \
	case "$$REPLY" in \
		[yY]|[yY][eE][sS]) ;; \
		*) echo "$(YELLOW)Cancelled$(RESET)"; exit 0 ;; \
	esac
	@$(COMPOSE) down -v
	@rm -rf ./data/mysql_1171
	@mkdir -p ./data/mysql_1171
	@echo "$(GREEN)✓ Volumes and bind-mounted MySQL data removed$(RESET)"

destroy: clean-volumes ## Completely remove all containers, networks, and volumes
	@echo "$(RED)Destroying entire OTServer Docker setup...$(RESET)"
	$(COMPOSE) down -v
	docker network rm $(DOCKER_NETWORK) 2>/dev/null || true
	@echo "$(GREEN)✓ Complete destruction done$(RESET)"

# Network Commands
network-inspect: ## Inspect docker network
	@echo "$(BLUE)OTServer Network Details:$(RESET)"
	docker network inspect $(DOCKER_NETWORK)

network-create: ## Create docker network (if not exists)
	@docker network create $(DOCKER_NETWORK) 2>/dev/null && echo "$(GREEN)✓ Network created$(RESET)" || echo "$(BLUE)Network already exists$(RESET)"

# Utility Commands
env-init: ## Criar .env a partir de .env.example com senhas fortes aleatorias
	@if [ -f ./scripts/init-env.sh ]; then \
		if [ "$(FORCE)" = "1" ]; then sh ./scripts/init-env.sh --force; else sh ./scripts/init-env.sh; fi; \
	elif command -v pwsh >/dev/null 2>&1; then \
		if [ "$(FORCE)" ; then pwsh -NoProfile -ExecutionPolicy Bypass -File ./scripts/init-env.ps1 -Force; else pwsh -NoProfile -ExecutionPolicy Bypass -File ./scripts/init-env.ps1; fi; \
	elif command -v powershell.exe >/dev/null 2>&1; then \
		if [ "$(FORCE)" = "1" ]; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\\scripts\\init-env.ps1 -Force; else powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\\scripts\\init-env.ps1; fi; \
	else \
		echo "$(RED)Erro: scripts/init-env.sh nao encontrado e nem pwsh nem powershell.exe esta disponivel$(RESET)"; exit 1; \
	fi

env-update: ## Adicionar novas variaveis do .env.example no .env sem alterar valores existentes
	@if [ -f ./scripts/update-env.sh ]; then \
		sh ./scripts/update-env.sh; \
	elif command -v pwsh >/dev/null 2>&1; then \
		pwsh -NoProfile -ExecutionPolicy Bypass -File ./scripts/update-env.ps1; \
	elif command -v powershell.exe >/dev/null 2>&1; then \
		powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\\scripts\\update-env.ps1; \
	else \
		echo "$(RED)Erro: scripts/update-env.sh nao encontrado e nem pwsh nem powershell.exe esta disponivel$(RESET)"; exit 1; \
	fi

traefik-detect: ## Detectar Traefik externo rodando na VPS e configurar automaticamente no .env
	@if [ -f ./scripts/detect-traefik.sh ]; then \
		sh ./scripts/detect-traefik.sh; \
	elif command -v pwsh >/dev/null 2>&1; then \
		pwsh -NoProfile -ExecutionPolicy Bypass -File ./scripts/detect-traefik.ps1; \
	elif command -v powershell.exe >/dev/null 2>&1; then \
		powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\\scripts\\detect-traefik.ps1; \
	else \
		echo "$(RED)Erro: scripts/detect-traefik.sh nao encontrado e nem pwsh nem powershell.exe esta disponivel$(RESET)"; exit 1; \
	fi

env: ## Show environment variables from .env
	@echo "$(BLUE)OTServer Environment Variables:$(RESET)"
	@if [ -f .env ]; then cat .env | grep -v '^#' | grep -v '^$$'; else echo "$(RED)Erro: .env nao encontrado. Execute 'make env-init'$(RESET)"; exit 1; fi

lfs-pull: ## Pull only Git LFS files (without deploying containers)
	@if ! git lfs version >/dev/null 2>&1; then \
		echo "$(RED)Erro: Git LFS nao encontrado. Instale o git-lfs primeiro.$(RESET)"; \
		exit 1; \
	fi
	@echo "$(GREEN)Pulling Git LFS files...$(RESET)"
	git lfs install
	git lfs pull
	@echo "$(GREEN)✓ Git LFS files updated$(RESET)"

deploy-vps: ## Pull Git LFS data, validate the map and deploy the game containers
	@sh ./scripts/deploy-vps.sh

config: ## Show current docker-compose configuration
	$(COMPOSE) config

version: ## Show Docker and docker-compose versions
	@echo "$(BLUE)Docker Versions:$(RESET)"
	docker --version
	$(COMPOSE) version

info: ## Show full system information
	@echo "$(BLUE)OTServer System Information:$(RESET)"
	@echo "Project Name: $(PROJECT_NAME)"
	@echo "Network: $(DOCKER_NETWORK)"
	@echo "Traefik Mode: $$($(COMPOSE) --traefik-mode)"
	@echo "Security Shield: $$($(COMPOSE) --security-enabled)"
	@echo ""
	@$(MAKE) version
	@echo ""
	@$(MAKE) status

# Quick Start Sequence
quickstart: validate build up init status ## Quick start: validate, build, up, init, status
	@echo "$(GREEN)✓ OTServer is ready!$(RESET)"
	@echo ""
	@echo "$(YELLOW)Access your server:$(RESET)"
	@echo "  Game Server: localhost:7171 (login), localhost:7172 (game)"
	@echo "  Website: http://localhost"
	@echo "  Database: localhost:3306"

# Development Commands
dev-web: build-web-fast ## Fast development build for website changes
	@echo "$(GREEN)✓ Website updated with fast build$(RESET)"

dev-web-nocache: build-web-fast-nocache ## Fastest development build for website changes (no cache)
	@echo "$(GREEN)✓ Website updated with nocache build$(RESET)"

dev-restart-web: ## Restart only the web service (fastest for code changes)
	@echo "$(GREEN)Restarting website service...$(RESET)"
	$(COMPOSE) restart otserver-web
	@echo "$(GREEN)✓ Website service restarted$(RESET)"

# Default target
.DEFAULT_GOAL := help
