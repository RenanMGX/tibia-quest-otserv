$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$envPath = Join-Path $root ".env"

if (-not (Test-Path $envPath)) {
    Write-Host "[ERRO] Arquivo .env nao encontrado. Execute 'make env-init' primeiro." -ForegroundColor Red
    exit 1
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "[ERRO] Docker nao encontrado no PATH." -ForegroundColor Red
    exit 1
}

$containers = & docker ps --format '{{.Names}}|{{.Image}}' 2>$null
$traefikContainer = $null

foreach ($line in $containers) {
    if ([string]::IsNullOrWhiteSpace($line)) { continue }
    $parts = $line -split '\|', 2
    $cname = $parts[0]
    $cimage = if ($parts.Count -gt 1) { $parts[1] } else { "" }
    if ($cname -eq "otserver-traefik") { continue }
    if ($cname -match '(?i)traefik' -or $cimage -match '(?i)traefik') {
        $traefikContainer = $cname
        break
    }
}

if (-not $traefikContainer) {
    Write-Host "[ERRO] Nenhum container Traefik externo em execucao foi encontrado." -ForegroundColor Red
    Write-Host "       Verifique com 'docker ps' se o Traefik esta rodando." -ForegroundColor Yellow
    exit 1
}

Write-Host "[INFO] Traefik encontrado: $traefikContainer" -ForegroundColor Cyan

$networks = (& docker inspect $traefikContainer --format '{{range $k,$v := .NetworkSettings.Networks}}{{println $k}}{{end}}' 2>$null) |
    Where-Object { -not [string]::IsNullOrWhiteSpace($_) }

$detectedNetwork = $networks | Where-Object { $_ -match '(?i)(traefik|proxy|web|public|dokploy|coolify|easypanel)' } | Select-Object -First 1
if (-not $detectedNetwork) {
    $detectedNetwork = $networks | Where-Object { $_ -notin @('bridge', 'host', 'none') } | Select-Object -First 1
}
if (-not $detectedNetwork) {
    $detectedNetwork = $networks | Select-Object -First 1
}

if (-not $detectedNetwork) {
    Write-Host "[ERRO] Nao foi possivel identificar nenhuma rede Docker no container '$traefikContainer'." -ForegroundColor Red
    exit 1
}

$argsLines = & docker inspect $traefikContainer --format '{{range .Config.Cmd}}{{println .}}{{end}}{{range .Args}}{{println .}}{{end}}' 2>$null
$envLines = & docker inspect $traefikContainer --format '{{range .Config.Env}}{{println .}}{{end}}' 2>$null

$epHttp = $null
$epHttps = $null
$certResolver = $null

foreach ($a in $argsLines) {
    if (-not $epHttp -and $a -match '(?i)^--entrypoints\.([^.=]+)\.address=.*:80$') { $epHttp = $Matches[1] }
    if (-not $epHttps -and $a -match '(?i)^--entrypoints\.([^.=]+)\.address=.*:443$') { $epHttps = $Matches[1] }
    if (-not $certResolver -and $a -match '(?i)^--certificatesresolvers\.([^.=]+)\.acme\.') { $certResolver = $Matches[1] }
}

foreach ($e in $envLines) {
    if (-not $epHttp -and $e -match '(?i)^TRAEFIK_ENTRYPOINTS_([^_=]+)_ADDRESS=.*:80$') { $epHttp = $Matches[1].ToLowerInvariant() }
    if (-not $epHttps -and $e -match '(?i)^TRAEFIK_ENTRYPOINTS_([^_=]+)_ADDRESS=.*:443$') { $epHttps = $Matches[1].ToLowerInvariant() }
    if (-not $certResolver -and $e -match '(?i)^TRAEFIK_CERTIFICATESRESOLVERS_([^_=]+)_ACME') { $certResolver = $Matches[1].ToLowerInvariant() }
}

function Set-EnvVar {
    param([string]$Key, [string]$Value)
    $text = [System.IO.File]::ReadAllText($envPath, [System.Text.Encoding]::UTF8)
    $newline = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
    $lines = $text -split "`r?`n"
    $replaced = $false
    $updated = foreach ($l in $lines) {
        if (-not $replaced -and $l -match "^\s*$([regex]::Escape($Key))=") {
            $replaced = $true
            "$Key=$Value"
        } else {
            $l
        }
    }
    if (-not $replaced) {
        $updated = @($updated) + @("$Key=$Value")
    }
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($envPath, ($updated -join $newline), $utf8NoBom)
}

Set-EnvVar -Key "TRAEFIK_MODE" -Value "external"
Set-EnvVar -Key "TRAEFIK_EXTERNAL_NETWORK" -Value $detectedNetwork
if ($epHttp) { Set-EnvVar -Key "TRAEFIK_ENTRYPOINT_HTTP" -Value $epHttp }
if ($epHttps) { Set-EnvVar -Key "TRAEFIK_ENTRYPOINT_HTTPS" -Value $epHttps }
if ($certResolver) { Set-EnvVar -Key "TRAEFIK_CERT_RESOLVER" -Value $certResolver }

Write-Host ""
Write-Host "[OK] .env atualizado para o Traefik externo '$traefikContainer':" -ForegroundColor Green
Write-Host "  TRAEFIK_MODE=external"
Write-Host "  TRAEFIK_EXTERNAL_NETWORK=$detectedNetwork"
Write-Host ("  TRAEFIK_ENTRYPOINT_HTTP=" + $(if ($epHttp) { $epHttp } else { "(mantido valor atual do .env)" }))
Write-Host ("  TRAEFIK_ENTRYPOINT_HTTPS=" + $(if ($epHttps) { $epHttps } else { "(mantido valor atual do .env)" }))
Write-Host ("  TRAEFIK_CERT_RESOLVER=" + $(if ($certResolver) { $certResolver } else { "(mantido valor atual do .env)" }))
Write-Host ""
Write-Host "Agora execute: make build-up" -ForegroundColor Yellow
