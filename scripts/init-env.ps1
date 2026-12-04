param(
    [switch]$Force
)

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$templatePath = Join-Path $root ".env.example"
$envPath = Join-Path $root ".env"

if (-not (Test-Path $templatePath)) {
    throw "Arquivo modelo nao encontrado: $templatePath"
}

if ((Test-Path $envPath) -and -not $Force) {
    Write-Host "[OK] .env ja existe; nenhum valor sera sobrescrito." -ForegroundColor Yellow
    exit 0
}

function New-RandomSecret {
    $bytes = New-Object byte[] 32
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try {
        $rng.GetBytes($bytes)
    } finally {
        $rng.Dispose()
    }

    return [Convert]::ToBase64String($bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_')
}

$lines = Get-Content -LiteralPath $templatePath
$output = foreach ($line in $lines) {
    if ($line -match '^([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
        $key = $Matches[1]
        if ($key -match '(PASSWORD|PASS|SECRET|TOKEN|API_KEY|PRIVATE_KEY|PRICE_KEY)$') {
            "$key=$(New-RandomSecret)"
        } else {
            $line
        }
    } else {
        $line
    }
}

Set-Content -LiteralPath $envPath -Value $output -Encoding UTF8
Write-Host "[OK] .env criado a partir de .env.example com senhas fortes aleatorias." -ForegroundColor Green
