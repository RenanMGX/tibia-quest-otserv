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

$existingValues = @{}
if ((Test-Path $envPath) -and $Force) {
    $existingText = [System.IO.File]::ReadAllText($envPath, [System.Text.Encoding]::UTF8)
    foreach ($existingLine in ($existingText -split "`r?`n")) {
        if ($existingLine -match '^([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
            $existingValues[$Matches[1]] = $Matches[2]
        }
    }
}

$templateText = [System.IO.File]::ReadAllText($templatePath, [System.Text.Encoding]::UTF8)
$lines = $templateText -split "`r?`n"
$output = foreach ($line in $lines) {
    if ($line -match '^([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
        $key = $Matches[1]
        if ($key -match '(PASSWORD|PASS|SECRET|TOKEN|API_KEY|PRIVATE_KEY|PRICE_KEY)$') {
            if ($Force -and $existingValues.ContainsKey($key)) {
                $existingValue = $existingValues[$key]
                if (-not [string]::IsNullOrWhiteSpace($existingValue)) {
                    "$key=$existingValue"
                } else {
                    "$key=$(New-RandomSecret)"
                }
            } else {
                "$key=$(New-RandomSecret)"
            }
        } else {
            $line -replace '\s+#.*$', ''
        }
    } else {
        $line
    }
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllLines($envPath, [string[]]$output, $utf8NoBom)
Write-Host "[OK] .env criado a partir de .env.example com senhas fortes aleatorias." -ForegroundColor Green
