@echo off
REM OTServer Database Backup Script (Windows)
REM Usage: backup-db.bat [output-dir]

setlocal enabledelayedexpansion

set "BACKUP_DIR=%1"
if "!BACKUP_DIR!"=="" set "BACKUP_DIR=."

for /f "tokens=2-4 delims=/ " %%a in ('date /t') do (set mydate=%%c%%a%%b)
for /f "tokens=1-2 delims=/:" %%a in ('time /t') do (set mytime=%%a%%b)
set "TIMESTAMP=!mydate!_!mytime!"
set "BACKUP_FILE=!BACKUP_DIR!\otserver_backup_!TIMESTAMP!.sql"

echo ==========================================
echo OTServer Database Backup Script (Windows)
echo ==========================================
echo Timestamp: !TIMESTAMP!
echo Output: !BACKUP_FILE!
echo.

REM Check if docker is running
docker ps | findstr /R "otserver-db" >nul
if errorlevel 1 (
    echo ERROR: otserver-db container is not running!
    echo Start it with: docker-compose up -d
    exit /b 1
)

REM Check if .env exists
if not exist .env (
    echo ERROR: .env file not found!
    exit /b 1
)

echo Starting backup...
echo.

REM Extract values from .env
for /f "usebackq tokens=* delims=" %%a in (.env) do (
    for /f "tokens=1,* delims==" %%b in ("%%a") do (
        if "%%b"=="MYSQL_USER" set "MYSQL_USER=%%c"
        if "%%b"=="MYSQL_PASSWORD" set "MYSQL_PASSWORD=%%c"
        if "%%b"=="MYSQL_DATABASE" set "MYSQL_DATABASE=%%c"
    )
)

REM Create backup directory if it doesn't exist
if not exist "!BACKUP_DIR!" mkdir "!BACKUP_DIR!"

echo Database: !MYSQL_DATABASE!
echo User: !MYSQL_USER!
echo.

REM Execute backup
docker exec otserver-db mysqldump ^
    -u!MYSQL_USER! ^
    -p!MYSQL_PASSWORD! ^
    --single-transaction ^
    --quick ^
    --lock-tables=false ^
    !MYSQL_DATABASE! > "!BACKUP_FILE!"

if errorlevel 1 (
    echo.
    echo X Backup failed!
    del "!BACKUP_FILE!"
    exit /b 1
) else (
    echo.
    echo [OK] Backup completed successfully!
    echo File: !BACKUP_FILE!
    echo.
    echo To restore this backup later, run:
    echo   docker exec -i otserver-db mysql -u!MYSQL_USER! -p!MYSQL_PASSWORD! !MYSQL_DATABASE! ^< !BACKUP_FILE!
    exit /b 0
)
