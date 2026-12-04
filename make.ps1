#!/usr/bin/env pwsh
# OTServer Make Wrapper Script (Windows PowerShell)
# Provides make-like functionality for the Makefile

param(
    [string]$Command = "help"
)

# Variables
$COMPOSE = "docker-compose"
$PROJECT_NAME = "otserver"
$DOCKER_NETWORK = "otserver-net"

function Show-Help {
    Write-Host "OTServer Docker Compose Makefile" -ForegroundColor Blue
    Write-Host "=================================" -ForegroundColor Blue
    Write-Host ""
    Write-Host "INICIAR/PARAR:" -ForegroundColor Yellow
    Write-Host "  make.ps1 up              Iniciar todos os servicos"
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
    Write-Host "  make.ps1 build-web       Build apenas do website"
    Write-Host ""
    Write-Host "LOGS E STATUS:" -ForegroundColor Yellow
    Write-Host "  make.ps1 status          Mostrar status dos containers"
    Write-Host "  make.ps1 logs            Ver logs de tudo (follow mode)"
    Write-Host "  make.ps1 logs-game       Ver logs do game server"
    Write-Host "  make.ps1 logs-web        Ver logs do website"
    Write-Host "  make.ps1 logs-db         Ver logs do banco"
    Write-Host "  make.ps1 ps              Listar containers rodando"
    Write-Host ""
    Write-Host "SHELL/ACESSO:" -ForegroundColor Yellow
    Write-Host "  make.ps1 shell-game      Acessar bash do game server"
    Write-Host "  make.ps1 shell-web       Acessar shell do website"
    Write-Host "  make.ps1 shell-db        Acessar MySQL shell"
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
    Write-Host "  make.ps1 clean           Remover containers nao usados"
    Write-Host "  make.ps1 clean-volumes   Remover volumes (DELETA DADOS)"
    Write-Host "  make.ps1 destroy         Remover tudo"
    Write-Host ""
    Write-Host "QUICK START:" -ForegroundColor Yellow
    Write-Host "  make.ps1 env-init        Criar .env a partir do template com senhas aleatorias"
    Write-Host "  make.ps1 quickstart      validate + build + up + init + status"
    Write-Host ""
}

function Execute-PruneImages {
    Write-Host "Removing dangling Docker images and stopped containers..." -ForegroundColor Yellow
    docker container prune -f
    docker image prune -f
    docker network prune -f
    Write-Host "[OK] Dangling images removed; build cache preserved" -ForegroundColor Green
}

function Execute-Build {
    Write-Host "Building docker images..." -ForegroundColor Green
    & $COMPOSE build
    Execute-PruneImages
    Write-Host "[OK] Images built" -ForegroundColor Green
}

function Execute-BuildFast {
    Write-Host "Building docker images (fast)..." -ForegroundColor Green
    & $COMPOSE build
    Execute-PruneImages
    Write-Host "[OK] Images built" -ForegroundColor Green
}

function Execute-BuildUp {
    Write-Host "Building and starting OTServer services..." -ForegroundColor Green
    & $COMPOSE up --build -d
    Execute-PruneImages
    Write-Host "[OK] Services started" -ForegroundColor Green
    Show-Status
}

function Execute-Up {
    Write-Host "Starting OTServer services..." -ForegroundColor Green
    & $COMPOSE up -d
    Write-Host "[OK] Services started" -ForegroundColor Green
    Show-Status
}

function Execute-Down {
    Write-Host "Stopping OTServer services..." -ForegroundColor Yellow
    & $COMPOSE down
    Write-Host "[OK] Services stopped" -ForegroundColor Green
}

function Execute-Stop {
    Write-Host "Stopping services..." -ForegroundColor Yellow
    & $COMPOSE stop
    Write-Host "[OK] Services stopped" -ForegroundColor Green
}

function Execute-Start {
    Write-Host "Starting services..." -ForegroundColor Green
    & $COMPOSE start
    Write-Host "[OK] Services started" -ForegroundColor Green
}

function Execute-Restart {
    Write-Host "Restarting services..." -ForegroundColor Yellow
    & $COMPOSE restart
    Write-Host "[OK] Services restarted" -ForegroundColor Green
}

function Execute-StopGame {
    Write-Host "Stopping game server..." -ForegroundColor Yellow
    & $COMPOSE stop otserver-game
    Write-Host "[OK] Game server stopped" -ForegroundColor Green
}

function Execute-StartGame {
    Write-Host "Starting game server..." -ForegroundColor Green
    & $COMPOSE start otserver-game
    Write-Host "[OK] Game server started" -ForegroundColor Green
}

function Execute-RestartGame {
    Write-Host "Restarting game server..." -ForegroundColor Yellow
    & $COMPOSE restart otserver-game
    Write-Host "[OK] Game server restarted" -ForegroundColor Green
}

function Execute-BuildGame {
    Write-Host "Building game server image..." -ForegroundColor Green
    & $COMPOSE build otserver-game
    Execute-PruneImages
    Write-Host "[OK] Game server image built" -ForegroundColor Green
}

function Execute-BuildWeb {
    Write-Host "Building website image..." -ForegroundColor Green
    & $COMPOSE build otserver-web
    Execute-PruneImages
    Write-Host "[OK] Website image built" -ForegroundColor Green
}

function Execute-Logs {
    & $COMPOSE logs -f
}

function Execute-LogsGame {
    & $COMPOSE logs -f otserver-game
}

function Execute-LogsWeb {
    & $COMPOSE logs -f otserver-web
}

function Execute-LogsDb {
    & $COMPOSE logs -f otserver-db
}

function Show-Status {
    Write-Host "OTServer Services Status:" -ForegroundColor Blue
    & $COMPOSE ps
}

function Show-PS {
    Write-Host "OTServer Services Status:" -ForegroundColor Blue
    & $COMPOSE ps
}

function Execute-ShellGame {
    & $COMPOSE exec otserver-game bash
}

function Execute-ShellWeb {
    & $COMPOSE exec otserver-web sh
}

function Execute-ShellDb {
    $env_content = Get-Content .env -ErrorAction SilentlyContinue
    $mysql_root_password = $env_content | Select-String "MYSQL_ROOT_PASSWORD=" | ForEach-Object { $_.Line.Split('=')[1] }
    & $COMPOSE exec otserver-db mysql -u root -p"$mysql_root_password"
}

function Execute-Validate {
    Write-Host "Validating docker-compose.yml..." -ForegroundColor Green
    $output = & $COMPOSE config 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Configuration is valid" -ForegroundColor Green
    } else {
        Write-Host "[ERROR] Configuration has errors" -ForegroundColor Red
    }
}

function Execute-Test {
    Write-Host "Running health checks..." -ForegroundColor Green
    Write-Host "Checking database connection..." -ForegroundColor Blue
    $env_content = Get-Content .env -ErrorAction SilentlyContinue
    $mysql_root_password = $env_content | Select-String "MYSQL_ROOT_PASSWORD=" | ForEach-Object { $_.Line.Split('=')[1] }
    & $COMPOSE exec -T otserver-db mysqladmin ping -h localhost -uroot -p"$mysql_root_password"
    
    Write-Host "Checking game server..." -ForegroundColor Blue
    & $COMPOSE exec -T otserver-game nc -zv localhost 7171 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Game server not ready yet" -ForegroundColor Yellow
    }
    
    Write-Host "Checking website..." -ForegroundColor Blue
    & $COMPOSE exec -T otserver-web curl -f http://localhost/index.php 2> $null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Website is responding" -ForegroundColor Green
    } else {
        Write-Host "Website not ready yet" -ForegroundColor Yellow
    }
}

function Execute-Init {
    Write-Host "Initializing database..." -ForegroundColor Green
    if (Test-Path "sources\schema.sql") {
        Write-Host "Loading database schema only..." -ForegroundColor Blue
        $env_content = Get-Content .env -ErrorAction SilentlyContinue
        $mysql_root_password = $env_content | Select-String "MYSQL_ROOT_PASSWORD=" | ForEach-Object { $_.Line.Split('=')[1] }
        Get-Content "sources\schema.sql" | & $COMPOSE exec -T otserver-db mysql -u root -p"$mysql_root_password" otserv
        Write-Host "[OK] Database schema initialized" -ForegroundColor Green
    } else {
        Write-Host "[ERROR] sources\schema.sql not found" -ForegroundColor Red
    }
}

function Execute-DbMigrate {
    Write-Host "Applying website database migration..." -ForegroundColor Green
    $env_content = Get-Content .env -ErrorAction SilentlyContinue
    $mysql_root_password = $env_content | Select-String "MYSQL_ROOT_PASSWORD=" | ForEach-Object { $_.Line.Split('=')[1] }
    Get-Content "sources\schema_website.sql" | & $COMPOSE exec -T otserver-db mysql -u root -p"$mysql_root_password" otserv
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
    & $COMPOSE exec -T otserver-db mysqldump -u root -p"$mysql_root_password" --all-databases | Out-File "backups\otserver-backup-$timestamp.sql"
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
        & $COMPOSE down -v
        if (Test-Path ".\data\mysql") {
            Remove-Item ".\data\mysql" -Recurse -Force
        }
        New-Item -ItemType Directory -Force ".\data\mysql" | Out-Null
        Write-Host "[OK] Volumes and bind-mounted MySQL data removed" -ForegroundColor Green
    } else {
        Write-Host "Cancelled" -ForegroundColor Yellow
    }
}

function Execute-DbReset {
    Write-Host "WARNING: This permanently deletes .\data\mysql and every database record!" -ForegroundColor Red
    $response = Read-Host "Are you sure? [y/N]"
    if ($response -eq "y" -or $response -eq "Y" -or $response -eq "yes") {
        & $COMPOSE down
        if (Test-Path ".\data\mysql") {
            Remove-Item ".\data\mysql" -Recurse -Force
        }
        New-Item -ItemType Directory -Force ".\data\mysql" | Out-Null
        Write-Host "[OK] All MySQL data was deleted" -ForegroundColor Green
        Write-Host "Run 'make.ps1 up' to start OTServer with a fresh database" -ForegroundColor Blue
    } else {
        Write-Host "Cancelled" -ForegroundColor Yellow
    }
}

function Execute-Destroy {
    Write-Host "Destroying entire OTServer Docker setup..." -ForegroundColor Red
    & $COMPOSE down -v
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
    } elseif (Get-Command powershell.exe -ErrorAction SilentlyContinue) {
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\scripts\init-env.ps1"
    } else {
        Write-Host "[ERRO] Nenhum PowerShell encontrado." -ForegroundColor Red
    }
}

# Main switch
switch -CaseSensitive ($Command.ToLower()) {
    "help" { Show-Help }
    "build" { Execute-Build }
    "build-fast" { Execute-BuildFast }
    "build-up" { Execute-BuildUp }
    "up" { Execute-Up }
    "down" { Execute-Down }
    "stop" { Execute-Stop }
    "start" { Execute-Start }
    "restart" { Execute-Restart }
    "stop-game" { Execute-StopGame }
    "start-game" { Execute-StartGame }
    "restart-game" { Execute-RestartGame }
    "build-game" { Execute-BuildGame }
    "build-web" { Execute-BuildWeb }
    "logs" { Execute-Logs }
    "logs-game" { Execute-LogsGame }
    "logs-web" { Execute-LogsWeb }
    "logs-db" { Execute-LogsDb }
    "status" { Show-Status }
    "ps" { Show-PS }
    "shell-game" { Execute-ShellGame }
    "shell-web" { Execute-ShellWeb }
    "shell-db" { Execute-ShellDb }
    "validate" { Execute-Validate }
    "test" { Execute-Test }
    "init" { Execute-Init }
    "db-migrate" { Execute-DbMigrate }
    "db-backup" { Execute-DbBackup }
    "db-reset" { Execute-DbReset }
    "clean" { Execute-Clean }
    "prune-images" { Execute-PruneImages }
    "clean-volumes" { Execute-CleanVolumes }
    "destroy" { Execute-Destroy }
    "quickstart" { Execute-QuickStart }
    "env-init" { Execute-EnvInit }
    default {
        Write-Host "Unknown command: $Command" -ForegroundColor Red
        Write-Host ""
        Show-Help
    }
}
