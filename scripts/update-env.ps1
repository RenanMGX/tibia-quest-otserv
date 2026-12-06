$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$templatePath = Join-Path $root ".env.example"
$envPath = Join-Path $root ".env"

if (-not (Test-Path $templatePath)) {
    throw "Arquivo modelo nao encontrado: $templatePath"
}

if (-not (Test-Path $envPath)) {
    Write-Host "[INFO] .env nao encontrado. Criando a partir de .env.example..." -ForegroundColor Yellow
    & (Join-Path $PSScriptRoot "init-env.ps1")
    exit $LASTEXITCODE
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

$existingText = [System.IO.File]::ReadAllText($envPath, [System.Text.Encoding]::UTF8)
$existingKeys = New-Object 'System.Collections.Generic.HashSet[string]'
foreach ($existingLine in ($existingText -split "`r?`n")) {
    if ($existingLine -match '^\s*([A-Za-z_][A-Za-z0-9_]*)=') {
        [void]$existingKeys.Add($Matches[1])
    }
}

$templateText = [System.IO.File]::ReadAllText($templatePath, [System.Text.Encoding]::UTF8)
$templateLines = $templateText -split "`r?`n"

$pendingComments = New-Object 'System.Collections.Generic.List[string]'
$linesToAdd = New-Object 'System.Collections.Generic.List[string]'
$addedKeys = New-Object 'System.Collections.Generic.List[string]'

foreach ($line in $templateLines) {
    if ([string]::IsNullOrWhiteSpace($line)) {
        $pendingComments.Clear()
        continue
    }
    if ($line -match '^\s*#') {
        $pendingComments.Add($line)
        continue
    }
    if ($line -match '^([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
        $key = $Matches[1]
        if (-not $existingKeys.Contains($key)) {
            foreach ($comment in $pendingComments) {
                $linesToAdd.Add($comment)
            }
            if ($key -match '(PASSWORD|PASS|SECRET|TOKEN|API_KEY|PRIVATE_KEY|PRICE_KEY)$') {
                $linesToAdd.Add("$key=$(New-RandomSecret)")
            } else {
                $linesToAdd.Add($line)
            }
            $addedKeys.Add($key)
        }
    }
    $pendingComments.Clear()
}

if ($addedKeys.Count -eq 0) {
    Write-Host "[OK] .env ja esta atualizado; nenhuma variavel nova encontrada em .env.example." -ForegroundColor Green
    exit 0
}

foreach ($k in $addedKeys) {
    Write-Host "  + $k" -ForegroundColor Cyan
}

$newline = if ($existingText.Contains("`r`n")) { "`r`n" } else { "`n" }
$prefix = if ($existingText.Length -gt 0 -and -not $existingText.EndsWith("`n")) { $newline } else { "" }

$block = @(
    ""
    "# ============================================"
    "# Novas variaveis adicionadas de .env.example"
    "# ============================================"
) + $linesToAdd

$updatedText = $existingText + $prefix + ($block -join $newline) + $newline
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($envPath, $updatedText, $utf8NoBom)

Write-Host "[OK] $($addedKeys.Count) variavel(is) nova(s) adicionada(s) ao .env sem alterar valores existentes." -ForegroundColor Green
