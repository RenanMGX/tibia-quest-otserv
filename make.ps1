#!/usr/bin/env pwsh
# OTServer Make Wrapper Script (Windows PowerShell)
# Provides make-like functionality for the Makefile

param(
    [string]$Command = "help"
)

# Variables
$PROJECT_NAME = "otserver"
$DOCKER_NETWORK = "otserver-net"

function Get-TraefikMode {
    $mode = $env:TRAEFIK_MODE
    if ([string]::IsNullOrWhiteSpace($mode) -and (Test-Path ".env")) {
        $match = Get-Content ".env" | Where-Object { $_ -match '^\s*TRAEFIK_MODE\s*=' } | Select-Object -Last 1
        if ($match) {
            $mode = ($match -replace '^\s*TRAEFIK_MODE\s*=\s*', '') -replace '\s*#.*$', ''
            $mode = $mode.Trim().Trim('"').Trim("'")
        }
    }
    if ([string]::IsNullOrWhiteSpace($mode)) {
        return "disabled"
    }
    return $mode.ToLowerInvariant()
}

function Get-SecurityEnabled {
    $val = $env:SECURITY_ENABLED
    if ([string]::IsNullOrWhiteSpace($val) -and (Test-Path ".env")) {
        $match = Get-Content ".env" | Where-Object { $_ -match '^\s*SECURITY_ENABLED\s*=' } | Select-Object -Last 1
        if ($match) {
            $val = ($match -replace '^\s*SECURITY_ENABLED\s*=\s*', '') -replace '\s*#.*$', ''
            $val = $val.Trim().Trim('"').Trim("'")
        }
    }
    if ([string]::IsNullOrWhiteSpace($val)) {
        return $false
    }
    switch ($val.ToLowerInvariant()) {
        "true" { return $true }
        "1" { return $true }
        "yes" { return $true }
        "on" { return $true }
        "false" { return $false }
        "0" { return $false }
        "no" { return $false }
        "off" { return $false }
        default {
            Write-Host "[ERRO] SECURITY_ENABLED invalido no .env: '$val'. Valores aceitos: true, false." -ForegroundColor Red
            exit 1
        }
    }
}

function Get-SecurityProtectGame {
    $val = $env:SECURITY_PROTECT_GAME
    if ([string]::IsNullOrWhiteSpace($val) -and (Test-Path ".env")) {
        $match = Get-Content ".env" | Where-Object { $_ -match '^\s*SECURITY_PROTECT_GAME\s*=' } | Select-Object -Last 1
        if ($match) {
            $val = ($match -replace '^\s*SECURITY_PROTECT_GAME\s*=\s*', '') -replace '\s*#.*$', ''
            $val = $val.Trim().Trim('"').Trim("'")
        }
    }
    if ([string]::IsNullOrWhiteSpace($val)) {
        return $false
    }
    switch ($val.ToLowerInvariant()) {
        "true" { return $true }
        "1" { return $true }
        "yes" { return $true }
        "on" { return $true }
        "false" { return $false }
        "0" { return $false }
        "no" { return $false }
        "off" { return $false }
        default {
            Write-Host "[ERRO] SECURITY_PROTECT_GAME invalido no .env: '$val'. Valores aceitos: true, false." -ForegroundColor Red
            exit 1
        }
    }
}

function Invoke-Compose {
    $ComposeArgs = $args
    $env:DOCKER_BUILDKIT = "1"
    $env:COMPOSE_DOCKER_CLI_BUILD = "1"

    if (-not (Test-Path ".env")) {
        Write-Host "[ERRO] Arquivo .env nao encontrado. Execute 'make.ps1 env-init' primeiro." -ForegroundColor Red
        exit 1
    }

    $traefikMode = Get-TraefikMode
    $securityEnabled = Get-SecurityEnabled
    $securityProtectGame = Get-SecurityProtectGame

    $extNet = $env:TRAEFIK_EXTERNAL_NETWORK
    if ([string]::IsNullOrWhiteSpace($extNet) -and (Test-Path ".env")) {
        $m = Get-Content ".env" | Where-Object { $_ -match '^\s*TRAEFIK_EXTERNAL_NETWORK\s*=' } | Select-Object -Last 1
        if ($m) {
            $extNet = (($m -replace '^\s*TRAEFIK_EXTERNAL_NETWORK\s*=\s*', '') -replace '\s*#.*$', '').Trim().Trim('"').Trim("'")
        }
    }
    $isHostExt = [string]::IsNullOrWhiteSpace($extNet) -or ($extNet.ToLowerInvariant() -in @("host", "none"))

    $fileArgs = @("-f", "docker-compose.yml")
    if ($securityEnabled) {
        $fileArgs += @("-f", "docker/compose/docker-compose.security.yml")
        switch ($traefikMode) {
            "disabled" { $fileArgs += @("-f", "docker/compose/docker-compose.security.direct.yml") }
            "bundled" { $fileArgs += @("-f", "docker/compose/docker-compose.security.traefik.bundled.yml") }
            "external" {
                if ($isHostExt) {
                    $fileArgs += @("-f", "docker/compose/docker-compose.security.traefik.external-host.yml")
                }
                else {
                    $fileArgs += @("-f", "docker/compose/docker-compose.security.traefik.external.yml")
                }
            }
            default {
                Write-Host "[ERRO] TRAEFIK_MODE invalido no .env: '$traefikMode'. Valores aceitos: disabled, bundled, external." -ForegroundColor Red
                exit 1
            }
        }
        if ($securityProtectGame) {
            $fileArgs += @("-f", "docker/compose/docker-compose.security.game.yml")
        }
        else {
            $fileArgs += @("-f", "docker/compose/docker-compose.game-ports.yml")
        }
    }
    else {
        switch ($traefikMode) {
            "disabled" { $fileArgs += @("-f", "docker-compose.override.yml") }
            "bundled" { $fileArgs += @("-f", "docker/compose/docker-compose.game-ports.yml", "-f", "docker/compose/docker-compose.traefik.bundled.yml") }
            "external" {
                $fileArgs += @("-f", "docker/compose/docker-compose.game-ports.yml")
                if ($isHostExt) {
                    $fileArgs += @("-f", "docker/compose/docker-compose.traefik.external-host.yml")
                }
                else {
                    $fileArgs += @("-f", "docker/compose/docker-compose.traefik.external.yml")
                }
            }
            default {
                Write-Host "[ERRO] TRAEFIK_MODE invalido no .env: '$traefikMode'. Valores aceitos: disabled, bundled, external." -ForegroundColor Red
                exit 1
            }
        }
    }

    $baseArgs = $fileArgs + $ComposeArgs

    if (Get-Command docker -ErrorAction SilentlyContinue) {
        & docker compose version *> $null
        if ($LASTEXITCODE -eq 0) {
            & docker compose @baseArgs
            return
        }
    }

    if (Get-Command docker-compose -ErrorAction SilentlyContinue) {
        & docker-compose @baseArgs
        return
    }

    Write-Host "[ERRO] Docker Compose nao encontrado." -ForegroundColor Red
    exit 1
}

function Show-Help {
    Write-Host "OTServer Docker Compose Makefile" -ForegroundColor Blue
    Write-Host "=================================" -ForegroundColor Blue
    Write-Host ""
    Write-Host "INICIAR/PARAR:" -ForegroundColor Yellow
    Write-Host "  make.ps1 up              Iniciar todos os servicos"
    Write-Host "  make.ps1 run             Iniciar com atualizacao instantanea do web"
    Write-Host "  make.ps1 down            Parar todos os servicos"
    Write-Host "  make.ps1 restart         Reiniciar todos os servicos"
    Write-Host "  make.ps1 stop            Parar sem remover containers"
    Write-Host "  make.ps1 start           Iniciar containers parados"
    Write-Host "  make.ps1 stop-game       Parar apenas o game server"
    Write-Host "  make.ps1 start-game      Iniciar apenas o game server"
    Write-Host "  make.ps1 restart-game    Reiniciar apenas o game server"
    Write-Host ""
    Write-Host "BUILD:" -ForegroundColor Yellow
    Write-Host "  make.ps1 build           Build de todas as imagens"
    Write-Host "  make.ps1 build-fast      Build com cache"
    Write-Host "  make.ps1 build-up        Build + start de todos os servicos"
    Write-Host "  make.ps1 build-game      Build apenas do game server"
    Write-Host "  make.ps1 build-client    Build e restart do OTClient Redemption (WebClient/Updater)"
    Write-Host "  make.ps1 reload-webclient Rebuild/reload rapido do WebClient (otserver-client)"
    Write-Host "  make.ps1 build-web       Build apenas do website"
    Write-Host "  make.ps1 build-security  Build apenas do container de seguranca"
    Write-Host ""
    Write-Host "LOGS E STATUS:" -ForegroundColor Yellow
    Write-Host "  make.ps1 status          Mostrar status dos containers"
    Write-Host "  make.ps1 logs            Ver logs de tudo (follow mode)"
    Write-Host "  make.ps1 logs-game       Ver logs do game server"
    Write-Host "  make.ps1 logs-web        Ver logs do website"
    Write-Host "  make.ps1 logs-db         Ver logs do banco"
    Write-Host "  make.ps1 logs-pma        Ver logs do phpMyAdmin"
    Write-Host "  make.ps1 logs-traefik    Ver logs do Traefik proprio"
    Write-Host "  make.ps1 logs-security   Ver logs do container de seguranca"
    Write-Host "  make.ps1 security-status Ver IPs banidos e status do shield"
    Write-Host "  make.ps1 ps              Listar containers rodando"
    Write-Host ""
    Write-Host "SHELL/ACESSO:" -ForegroundColor Yellow
    Write-Host "  make.ps1 shell-game      Acessar bash do game server"
    Write-Host "  make.ps1 shell-web       Acessar shell do website"
    Write-Host "  make.ps1 shell-db        Acessar MySQL shell"
    Write-Host "  make.ps1 shell-pma       Acessar shell do phpMyAdmin"
    Write-Host ""
    Write-Host "VALIDACAO E TESTES:" -ForegroundColor Yellow
    Write-Host "  make.ps1 validate        Validar docker-compose.yml"
    Write-Host "  make.ps1 test            Executar health checks"
    Write-Host ""
    Write-Host "BANCO DE DADOS:" -ForegroundColor Yellow
    Write-Host "  make.ps1 init            Inicializar banco com schema"
    Write-Host "  make.ps1 db-migrate      Criar tabelas do website sem apagar dados"
    Write-Host "  make.ps1 db-backup       Fazer backup do banco"
    Write-Host "  make.ps1 db-reset        Apagar todos os dados do MySQL (com confirmacao)"
    Write-Host ""
    Write-Host "LIMPEZA:" -ForegroundColor Yellow
    Write-Host "  make.ps1 prune-images    Remover apenas imagens soltas"
    Write-Host "  make.ps1 prune-cache     Remover cache de build nao utilizado"
    Write-Host "  make.ps1 prune-docker    Remover recursos Docker nao usados e build cache"
    Write-Host "  make.ps1 prune-system    Limpeza completa (docker system prune -a)"
    Write-Host "  make.ps1 prune-all       Limpeza completa com volumes (docker system prune -a --volumes)"
    Write-Host "  make.ps1 clean           Remover containers nao usados"
    Write-Host "  make.ps1 clean-volumes   Remover volumes (DELETA DADOS)"
    Write-Host "  make.ps1 destroy         Remover tudo"
    Write-Host ""
    Write-Host "QUICK START:" -ForegroundColor Yellow
    Write-Host "  make.ps1 env-init        Criar .env a partir do template com senhas aleatorias"
    Write-Host "  make.ps1 env-update      Adicionar variaveis novas do .env.example sem sobrescrever .env"
    Write-Host "  make.ps1 traefik-detect  Detectar Traefik externo rodando e configurar no .env"
    Write-Host "  make.ps1 lfs-pull        Baixar apenas os arquivos Git LFS"
    Write-Host "  make.ps1 quickstart      validate + build + up + init + status"
    Write-Host "  make.ps1 info            Mostrar informacoes do sistema e modo Traefik"
    Write-Host "  make.ps1 version         Mostrar versoes do Docker e Compose"
    Write-Host ""
}

function Execute-PruneImages {
    Write-Host "Removing dangling Docker images and stopped containers..." -ForegroundColor Yellow
    docker container prune -f
    docker image prune -f
    docker network prune -f
    Write-Host "[OK] Dangling images removed; build cache preserved" -ForegroundColor Green
}

function Execute-PruneDocker {
    Write-Host "Removing unused Docker resources..." -ForegroundColor Yellow
    docker container prune -f
    docker image prune -a -f
    docker network prune -f
    docker builder prune -a -f
    Write-Host "[OK] Unused Docker resources removed; volumes preserved" -ForegroundColor Green
}

function Execute-PruneCache {
    Write-Host "Removing unused Docker build cache..." -ForegroundColor Yellow
    docker builder prune -f
    Write-Host "[OK] Unused build cache removed" -ForegroundColor Green
}

function Execute-PruneSystem {
    Write-Host "Running full Docker system prune (-a)..." -ForegroundColor Yellow
    docker system prune -a -f
    Write-Host "[OK] Unused containers, networks, images and build cache removed; volumes preserved" -ForegroundColor Green
}

function Execute-PruneAll {
    Write-Host "WARNING: This will run 'docker system prune -a --volumes' and remove all unused volumes!" -ForegroundColor Red
    Write-Host "Volumes may contain persistent application data." -ForegroundColor Red
    $response = Read-Host "Are you sure? [y/N]"
    if ($response -eq "y" -or $response -eq "Y" -or $response -eq "yes") {
        Write-Host "Running Docker system prune (-a --volumes)..." -ForegroundColor Yellow
        docker system prune -a --volumes -f
        Write-Host "[OK] All unused Docker resources and volumes removed" -ForegroundColor Green
    }
    else {
        Write-Host "Cancelled" -ForegroundColor Yellow
    }
}

function Execute-Build {
    Write-Host "Building docker images..." -ForegroundColor Green
    Invoke-Compose build
    Execute-PruneImages
    Write-Host "[OK] Images built" -ForegroundColor Green
}

function Execute-BuildFast {
    Write-Host "Building docker images (fast)..." -ForegroundColor Green
    Invoke-Compose build
    Execute-PruneImages
    Write-Host "[OK] Images built" -ForegroundColor Green
}

function Execute-BuildUp {
    $traefikMode = Get-TraefikMode
    $securityEnabled = Get-SecurityEnabled
    Write-Host "Building and starting OTServer services (TRAEFIK_MODE=$traefikMode, SECURITY_ENABLED=$securityEnabled)..." -ForegroundColor Green
    Invoke-Compose up -d otserver-db
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    $services = @("otserver-client", "otserver-game", "otserver-payment-worker", "otserver-web", "otserver-phpmyadmin")
    if ($securityEnabled) {
        $services += "otserver-security"
    }
    Invoke-Compose up --build -d --remove-orphans @services
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    if ($traefikMode -eq "bundled") {
        Write-Host "Starting bundled Traefik proxy..." -ForegroundColor Green
        Invoke-Compose up -d otserver-traefik
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
    Execute-PruneImages
    Write-Host "[OK] Services started" -ForegroundColor Green
    Show-Status
}

function Execute-Up {
    $traefikMode = Get-TraefikMode
    $securityEnabled = Get-SecurityEnabled
    Write-Host "Starting OTServer services (TRAEFIK_MODE=$traefikMode, SECURITY_ENABLED=$securityEnabled)..." -ForegroundColor Green
    Invoke-Compose up -d --remove-orphans
    Write-Host "[OK] Services started" -ForegroundColor Green
    Show-Status
}

function Execute-Run {
    Execute-Up
    Write-Host "Website live directory: ./web_site -> /var/www/html" -ForegroundColor Blue
    Write-Host "Edit PHP, HTML, CSS or JS and refresh the browser" -ForegroundColor Blue
}

function Execute-Down {
    Write-Host "Stopping OTServer services..." -ForegroundColor Yellow
    Invoke-Compose down --remove-orphans
    Write-Host "[OK] Services stopped" -ForegroundColor Green
}

function Execute-Stop {
    Write-Host "Stopping services..." -ForegroundColor Yellow
    Invoke-Compose stop
    Write-Host "[OK] Services stopped" -ForegroundColor Green
}

function Execute-Start {
    Write-Host "Starting services..." -ForegroundColor Green
    Invoke-Compose start
    Write-Host "[OK] Services started" -ForegroundColor Green
}

function Execute-Restart {
    Write-Host "Restarting services..." -ForegroundColor Yellow
    Invoke-Compose restart
    Write-Host "[OK] Services restarted" -ForegroundColor Green
}

function Execute-StopGame {
    Write-Host "Stopping game server..." -ForegroundColor Yellow
    Invoke-Compose stop otserver-game
    Write-Host "[OK] Game server stopped" -ForegroundColor Green
}

function Execute-StartGame {
    Write-Host "Starting game server..." -ForegroundColor Green
    Invoke-Compose start otserver-game
    Write-Host "[OK] Game server started" -ForegroundColor Green
}

function Execute-RestartGame {
    Write-Host "Restarting game server..." -ForegroundColor Yellow
    Invoke-Compose restart otserver-game
    Write-Host "[OK] Game server restarted" -ForegroundColor Green
}

function Execute-BuildGame {
    Write-Host "Building game server image..." -ForegroundColor Green
    Invoke-Compose build otserver-game
    Execute-PruneImages
    Write-Host "[OK] Game server image built" -ForegroundColor Green
}

function Execute-BuildClient {
    Write-Host "Building OTClient Redemption image (otserver-client)..." -ForegroundColor Green
    Invoke-Compose build otserver-client
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    Execute-PruneImages
    Write-Host "Restarting client service..." -ForegroundColor Green
    Invoke-Compose up -d --no-deps otserver-client
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    Write-Host "[OK] Client service rebuilt and restarted" -ForegroundColor Green
}

function Execute-ReloadWebClient {
    Write-Host "Rebuilding and reloading browser client (otserver-client)..." -ForegroundColor Green
    Invoke-Compose up -d --build --no-deps otserver-client
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    Write-Host "[OK] Browser client updated and reloaded" -ForegroundColor Green
}

function Execute-BuildWeb {
    Write-Host "Building website image..." -ForegroundColor Green
    Invoke-Compose build otserver-web
    Execute-PruneImages
    Write-Host "[OK] Website image built" -ForegroundColor Green
}

function Execute-BuildSecurity {
    Write-Host "Building security shield image..." -ForegroundColor Green
    Invoke-Compose build otserver-security
    Execute-PruneImages
    Invoke-Compose up -d otserver-security
    Write-Host "[OK] Security shield image built and restarted" -ForegroundColor Green
}

function Execute-Logs {
    Invoke-Compose logs -f
}

function Execute-LogsGame {
    Invoke-Compose logs -f otserver-game
}

function Execute-LogsWeb {
    Invoke-Compose logs -f otserver-web
}

function Execute-LogsClient {
    Invoke-Compose logs -f otserver-client
}

function Execute-LogsWebClient {
    $lines = if ($env:LINES) { $env:LINES } else { "200" }
    Invoke-Compose exec -T otserver-client sh -lc "if [ -s /tmp/webclient-debug.log ]; then tail -n $lines /tmp/webclient-debug.log; else echo 'Nenhum evento em /tmp/webclient-debug.log ainda.'; fi"
}

function Execute-LogsWebClientFollow {
    $lines = if ($env:LINES) { $env:LINES } else { "100" }
    Invoke-Compose exec otserver-client sh -lc "touch /tmp/webclient-debug.log && tail -n $lines -f /tmp/webclient-debug.log"
}

function Execute-LogsDb {
    Invoke-Compose logs -f otserver-db
}

function Execute-LogsPma {
    Invoke-Compose logs -f otserver-phpmyadmin
}

function Execute-LogsTraefik {
    Invoke-Compose logs -f otserver-traefik
}

function Execute-LogsSecurity {
    Invoke-Compose logs -f otserver-security
}

function Execute-SecurityStatus {
    Invoke-Compose exec otserver-security python3 /usr/local/bin/otserver-guardian.py status
}

function Show-Status {
    Write-Host "OTServer Services Status:" -ForegroundColor Blue
    Invoke-Compose ps
}

function Show-PS {
    Write-Host "OTServer Services Status:" -ForegroundColor Blue
    Invoke-Compose ps
}

function Execute-ShellGame {
    Invoke-Compose exec otserver-game bash
}

function Execute-ShellWeb {
    Invoke-Compose exec otserver-web sh
}

function Execute-ShellDb {
    $env_content = Get-Content .env -ErrorAction SilentlyContinue
    $mysql_root_password = $env_content | Select-String "MYSQL_ROOT_PASSWORD=" | ForEach-Object { $_.Line.Split('=')[1] }
    Invoke-Compose exec otserver-db mysql -u root -p"$mysql_root_password"
}

function Execute-ShellPma {
    Invoke-Compose exec otserver-phpmyadmin bash
}

function Execute-Validate {
    Write-Host "Validating docker-compose.yml..." -ForegroundColor Green
    $output = Invoke-Compose config 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Configuration is valid" -ForegroundColor Green
    }
    else {
        Write-Host "[ERROR] Configuration has errors" -ForegroundColor Red
        exit 1
    }
    Write-Host "Validating Client <-> Server <-> Website sync..." -ForegroundColor Green
    if (Get-Command py -ErrorAction SilentlyContinue) {
        & py -3 -B scripts/validate_client_server_sync.py
    }
    elseif (Get-Command python3 -ErrorAction SilentlyContinue) {
        & python3 -B scripts/validate_client_server_sync.py
    }
    else {
        & python -B scripts/validate_client_server_sync.py
    }
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Client/Server/Website sync check failed" -ForegroundColor Red
        exit 1
    }
}

function Execute-Test {
    Write-Host "Running health checks..." -ForegroundColor Green
    Write-Host "Checking database connection..." -ForegroundColor Blue
    $env_content = Get-Content .env -ErrorAction SilentlyContinue
    $mysql_root_password = $env_content | Select-String "MYSQL_ROOT_PASSWORD=" | ForEach-Object { $_.Line.Split('=')[1] }
    Invoke-Compose exec -T otserver-db mysqladmin ping -h localhost -uroot -p"$mysql_root_password"
    
    Write-Host "Checking game server..." -ForegroundColor Blue
    Invoke-Compose exec -T otserver-game nc -zv localhost 7171 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Game server not ready yet" -ForegroundColor Yellow
    }
    
    Write-Host "Checking website..." -ForegroundColor Blue
    Invoke-Compose exec -T otserver-web curl -f http://localhost/index.php 2> $null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Website is responding" -ForegroundColor Green
    }
    else {
        Write-Host "Website not ready yet" -ForegroundColor Yellow
    }
}

function Execute-Init {
    Write-Host "Initializing database..." -ForegroundColor Green
    if (Test-Path "sources\schema.sql") {
        Write-Host "Loading database schema only..." -ForegroundColor Blue
        $env_content = Get-Content .env -ErrorAction SilentlyContinue
        $mysql_root_password = $env_content | Select-String "MYSQL_ROOT_PASSWORD=" | ForEach-Object { $_.Line.Split('=')[1] }
        Get-Content "sources\schema.sql" | Invoke-Compose exec -T otserver-db mysql -u root -p"$mysql_root_password" otserv
        Write-Host "[OK] Database schema initialized" -ForegroundColor Green
    }
    else {
        Write-Host "[ERROR] sources\schema.sql not found" -ForegroundColor Red
    }
}

function Execute-DbMigrate {
    Write-Host "Applying website database migration..." -ForegroundColor Green
    $env_content = Get-Content .env -ErrorAction SilentlyContinue
    $mysql_root_password = $env_content | Select-String "MYSQL_ROOT_PASSWORD=" | ForEach-Object { $_.Line.Split('=')[1] }
    Get-Content "sources\schema_website.sql" | Invoke-Compose exec -T otserver-db mysql -u root -p"$mysql_root_password" otserv
    Write-Host "[OK] Website database migration applied" -ForegroundColor Green
}

function Execute-DbBackup {
    Write-Host "Creating database backup..." -ForegroundColor Green
    if (-not (Test-Path "backups")) {
        New-Item -ItemType Directory -Path "backups" | Out-Null
    }
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $env_content = Get-Content .env -ErrorAction SilentlyContinue
    $mysql_root_password = $env_content | Select-String "MYSQL_ROOT_PASSWORD=" | ForEach-Object { $_.Line.Split('=')[1] }
    Invoke-Compose exec -T otserver-db mysqldump -u root -p"$mysql_root_password" --all-databases | Out-File "backups\otserver-backup-$timestamp.sql"
    Write-Host "[OK] Backup created" -ForegroundColor Green
}

function Execute-Clean {
    Write-Host "Cleaning up Docker resources..." -ForegroundColor Yellow
    docker system prune -f
    Write-Host "[OK] Cleanup completed" -ForegroundColor Green
}

function Execute-CleanVolumes {
    Write-Host "WARNING: This will delete all data in volumes!" -ForegroundColor Red
    $response = Read-Host "Are you sure? [y/N]"
    if ($response -eq "y" -or $response -eq "Y" -or $response -eq "yes") {
        Invoke-Compose down -v --remove-orphans
        if (Test-Path ".\data\mysql_1171") {
            Remove-Item ".\data\mysql_1171" -Recurse -Force
        }
        New-Item -ItemType Directory -Force ".\data\mysql_1171" | Out-Null
        Write-Host "[OK] Volumes and bind-mounted MySQL data removed" -ForegroundColor Green
    }
    else {
        Write-Host "Cancelled" -ForegroundColor Yellow
    }
}

function Execute-DbReset {
    Write-Host "WARNING: This permanently deletes .\data\mysql_1171 and every database record!" -ForegroundColor Red
    $response = Read-Host "Are you sure? [y/N]"
    if ($response -eq "y" -or $response -eq "Y" -or $response -eq "yes") {
        Invoke-Compose down --remove-orphans
        if (Test-Path ".\data\mysql_1171") {
            Remove-Item ".\data\mysql_1171" -Recurse -Force
        }
        New-Item -ItemType Directory -Force ".\data\mysql_1171" | Out-Null
        Write-Host "[OK] All MySQL data was deleted" -ForegroundColor Green
        Write-Host "Run 'make.ps1 up' to start OTServer with a fresh database" -ForegroundColor Blue
    }
    else {
        Write-Host "Cancelled" -ForegroundColor Yellow
    }
}

function Execute-Destroy {
    Write-Host "Destroying entire OTServer Docker setup..." -ForegroundColor Red
    Invoke-Compose down -v --remove-orphans
    docker network rm $DOCKER_NETWORK 2> $null
    Write-Host "[OK] Complete destruction done" -ForegroundColor Green
}

function Execute-QuickStart {
    Execute-Validate
    Execute-Build
    Execute-Up
    Execute-Init
    Show-Status
    Write-Host ""
    Write-Host "[OK] OTServer is ready!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Access your server:" -ForegroundColor Yellow
    Write-Host "  Game Server: localhost:7171 (login), localhost:7172 (game)"
    Write-Host "  Website: http://localhost"
    Write-Host "  Database: localhost:3306"
}

function Execute-EnvInit {
    if (Get-Command pwsh -ErrorAction SilentlyContinue) {
        & pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\init-env.ps1"
    }
    elseif (Get-Command powershell.exe -ErrorAction SilentlyContinue) {
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\scripts\init-env.ps1"
    }
    else {
        Write-Host "[ERRO] Nenhum PowerShell encontrado." -ForegroundColor Red
    }
}

function Execute-EnvUpdate {
    if (Get-Command pwsh -ErrorAction SilentlyContinue) {
        & pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\update-env.ps1"
    }
    elseif (Get-Command powershell.exe -ErrorAction SilentlyContinue) {
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\scripts\update-env.ps1"
    }
    else {
        Write-Host "[ERRO] Nenhum PowerShell encontrado." -ForegroundColor Red
    }
}

function Execute-TraefikDetect {
    if (Get-Command pwsh -ErrorAction SilentlyContinue) {
        & pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\detect-traefik.ps1"
    }
    elseif (Get-Command powershell.exe -ErrorAction SilentlyContinue) {
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\scripts\detect-traefik.ps1"
    }
    else {
        Write-Host "[ERRO] Nenhum PowerShell encontrado." -ForegroundColor Red
    }
}

function Execute-LfsPull {
    & git lfs version *> $null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERRO] Git LFS nao encontrado. Instale o git-lfs primeiro." -ForegroundColor Red
        exit 1
    }
    Write-Host "Pulling Git LFS files..." -ForegroundColor Green
    & git lfs install
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    & git lfs pull
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    Write-Host "[OK] Git LFS files updated" -ForegroundColor Green
}

function Execute-Version {
    Write-Host "Docker Versions:" -ForegroundColor Blue
    docker --version
    Invoke-Compose version
}

function Execute-Info {
    Write-Host "OTServer System Information:" -ForegroundColor Blue
    Write-Host "Project Name: $PROJECT_NAME"
    Write-Host "Network: $DOCKER_NETWORK"
    Write-Host "Traefik Mode: $(Get-TraefikMode)"
    Write-Host "Security Shield: $(Get-SecurityEnabled)"
    Write-Host ""
    Execute-Version
    Write-Host ""
    Show-Status
}

# Main switch
switch -CaseSensitive ($Command.ToLower()) {
    "help" { Show-Help }
    "build" { Execute-Build }
    "build-fast" { Execute-BuildFast }
    "build-up" { Execute-BuildUp }
    "up" { Execute-Up }
    "run" { Execute-Run }
    "down" { Execute-Down }
    "stop" { Execute-Stop }
    "start" { Execute-Start }
    "restart" { Execute-Restart }
    "stop-game" { Execute-StopGame }
    "start-game" { Execute-StartGame }
    "restart-game" { Execute-RestartGame }
    "build-game" { Execute-BuildGame }
    "build-client" { Execute-BuildClient }
    "reload-webclient" { Execute-ReloadWebClient }
    "build-web" { Execute-BuildWeb }
    "build-security" { Execute-BuildSecurity }
    "logs" { Execute-Logs }
    "logs-game" { Execute-LogsGame }
    "logs-web" { Execute-LogsWeb }
    "logs-client" { Execute-LogsClient }
    "logs-webclient" { Execute-LogsWebClient }
    "logs-webclient-follow" { Execute-LogsWebClientFollow }
    "logs-db" { Execute-LogsDb }
    "logs-pma" { Execute-LogsPma }
    "logs-traefik" { Execute-LogsTraefik }
    "logs-security" { Execute-LogsSecurity }
    "security-status" { Execute-SecurityStatus }
    "status" { Show-Status }
    "ps" { Show-PS }
    "shell-game" { Execute-ShellGame }
    "shell-web" { Execute-ShellWeb }
    "shell-db" { Execute-ShellDb }
    "shell-pma" { Execute-ShellPma }
    "validate" { Execute-Validate }
    "test" { Execute-Test }
    "init" { Execute-Init }
    "db-migrate" { Execute-DbMigrate }
    "db-backup" { Execute-DbBackup }
    "db-reset" { Execute-DbReset }
    "clean" { Execute-Clean }
    "prune-images" { Execute-PruneImages }
    "prune-cache" { Execute-PruneCache }
    "prune-docker" { Execute-PruneDocker }
    "prune-system" { Execute-PruneSystem }
    "prune-all" { Execute-PruneAll }
    "clean-volumes" { Execute-CleanVolumes }
    "destroy" { Execute-Destroy }
    "quickstart" { Execute-QuickStart }
    "env-init" { Execute-EnvInit }
    "env-update" { Execute-EnvUpdate }
    "traefik-detect" { Execute-TraefikDetect }
    "lfs-pull" { Execute-LfsPull }
    "version" { Execute-Version }
    "info" { Execute-Info }
    default {
        Write-Host "Unknown command: $Command" -ForegroundColor Red
        Write-Host ""
        Show-Help
    }
}
