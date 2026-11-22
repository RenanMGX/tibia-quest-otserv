@echo off
REM OTServer Admin Management - Windows Batch Wrapper
REM Facilita o uso do script PowerShell no Windows

setlocal enabledelayedexpansion

REM Detecta o diretorio do script
set SCRIPT_DIR=%~dp0
set PS_SCRIPT=%SCRIPT_DIR%admin-manage.ps1

REM Verifica se o script PowerShell existe
if not exist "%PS_SCRIPT%" (
    echo [ERROR] Script not found: %PS_SCRIPT%
    exit /b 1
)

REM Passa todos os argumentos para o PowerShell
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%" %*

exit /b %ERRORLEVEL%
