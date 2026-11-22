#############################################################################
# OTServer Admin Management Script (Windows)
# Gerencia contas de admin via Docker
#############################################################################

param(
    [string]$Command = "help",
    [string]$Name = "",
    [string]$Password = "",
    [string]$Email = ""
)

function Write-InfoMsg {
    param([string]$message)
    Write-Host "[INFO] $message" -ForegroundColor Cyan
}

function Write-SuccessMsg {
    param([string]$message)
    Write-Host "[OK] $message" -ForegroundColor Green
}

function Write-ErrorMsg {
    param([string]$message)
    Write-Host "[ERROR] $message" -ForegroundColor Red
}

function Write-WarnMsg {
    param([string]$message)
    Write-Host "[WARNING] $message" -ForegroundColor Yellow
}

function Load-Environment {
    if (Test-Path ".env") {
        Get-Content .env | Where-Object { $_ -match "^MYSQL" -or $_ -match "^COMPOSE_PROJECT" -or $_ -match "^ADMIN" -or $_ -match "^MIN_PASSWORD" } | ForEach-Object {
            $key, $value = $_.Split('=', 2)
            if (-not [string]::IsNullOrWhiteSpace($key)) {
                [Environment]::SetEnvironmentVariable($key.Trim(), $value.Trim())
            }
        }
    }
}

function Get-SHA1Hash {
    param([string]$text)
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($text)
    $sha1 = New-Object System.Security.Cryptography.SHA1CryptoServiceProvider
    $hash = $sha1.ComputeHash($bytes)
    return [System.BitConverter]::ToString($hash).Replace("-", "").ToLower()
}

function Test-PasswordValid {
    param([string]$password, [string]$accountName)
    
    $minLength = $env:MIN_PASSWORD_LENGTH -as [int]
    if (-not $minLength) { $minLength = 10 }
    
    if ($password.Length -lt $minLength) {
        Write-ErrorMsg "Password too short! Minimum $minLength characters"
        return $false
    }
    
    if ($password -eq $accountName -or $password -like "*$accountName*") {
        Write-ErrorMsg "Password cannot contain the account name"
        return $false
    }
    
    return $true
}

function Test-AccountNameValid {
    param([string]$name)
    
    if (-not ($name -match "^[a-zA-Z0-9_]{3,32}$")) {
        Write-ErrorMsg "Invalid name! Use only letters, numbers and underscore (3-32 chars)"
        return $false
    }
    
    return $true
}

function Get-MySQLSettings {
    return @{
        Host = $env:MYSQL_HOST -or "otserver-db"
        Port = $env:MYSQL_PORT -or "3306"
        User = $env:MYSQL_USER -or "otserver"
        Password = $env:MYSQL_PASSWORD -or ""
        Database = $env:MYSQL_DATABASE -or "otserv"
        ProjectName = $env:COMPOSE_PROJECT_NAME -or "otserver"
        AdminType = $env:ADMIN_TYPE -or "5"
    }
}

function Invoke-MySQLQuery {
    param([string]$query)
    
    $settings = Get-MySQLSettings
    $container = "$($settings.ProjectName)-db"
    
    try {
        $result = docker exec -i $container mysql `
            -h $settings.Host `
            -u $settings.User `
            -p"$($settings.Password)" `
            $settings.Database `
            -e "$query" 2>$null
        return $result
    }
    catch {
        return $null
    }
}

function Test-DatabaseConnection {
    $settings = Get-MySQLSettings
    $container = "$($settings.ProjectName)-db"
    
    try {
        $null = docker exec $container mysqladmin `
            -h $settings.Host `
            -u $settings.User `
            -p"$($settings.Password)" ping 2>$null
        return $true
    }
    catch {
        Write-ErrorMsg "Cannot connect to database!"
        Write-InfoMsg "Check if container is running: docker ps | findstr otserver-db"
        return $false
    }
}

function CreateAdmin {
    param([string]$name, [string]$password, [string]$email)
    
    if ([string]::IsNullOrWhiteSpace($name) -or [string]::IsNullOrWhiteSpace($password)) {
        Write-ErrorMsg "Usage: admin-manage create <name> <password> [email]"
        return $false
    }
    
    if (-not (Test-AccountNameValid $name)) {
        return $false
    }
    
    if (-not (Test-PasswordValid $password $name)) {
        return $false
    }
    
    if (-not (Test-DatabaseConnection)) {
        return $false
    }
    
    $check_query = "SELECT COUNT(*) as count FROM accounts WHERE name='$name';"
    $exists = Invoke-MySQLQuery $check_query | Select-Object -Last 1
    
    if ([int]$exists -gt 0) {
        Write-ErrorMsg "Account '$name' already exists!"
        return $false
    }
    
    $passwordHash = Get-SHA1Hash $password
    $timestamp = [int][double]::Parse((Get-Date -UFormat %s))
    
    $settings = Get-MySQLSettings
    
    $query = "INSERT INTO accounts (name, password, type, email, creation, create_date) VALUES ('$name', '$passwordHash', $($settings.AdminType), '$email', $timestamp, $timestamp);"
    
    if (Invoke-MySQLQuery $query) {
        Write-SuccessMsg "Admin '$name' created successfully!"
        Write-InfoMsg "Email: $email"
        Write-WarnMsg "Keep the password in a safe place!"
        return $true
    }
    else {
        Write-ErrorMsg "Error creating admin!"
        return $false
    }
}

function DeleteAdmin {
    param([string]$name)
    
    if ([string]::IsNullOrWhiteSpace($name)) {
        Write-ErrorMsg "Usage: admin-manage delete <name>"
        return $false
    }
    
    if (-not (Test-DatabaseConnection)) {
        return $false
    }
    
    $settings = Get-MySQLSettings
    $check_query = "SELECT id FROM accounts WHERE name='$name' AND type=$($settings.AdminType);"
    $accountId = Invoke-MySQLQuery $check_query | Select-Object -Last 1
    
    if ([string]::IsNullOrWhiteSpace($accountId) -or $accountId -eq "id") {
        Write-ErrorMsg "Admin '$name' not found!"
        return $false
    }
    
    Write-WarnMsg "WARNING: You are about to delete admin account '$name'"
    $confirmation = Read-Host "Type 'YES' to confirm"
    
    if ($confirmation -ne "YES") {
        Write-InfoMsg "Operation cancelled"
        return $true
    }
    
    $deleteChars = Read-Host "Delete associated characters too? (y/n)"
    
    $query = "DELETE FROM accounts WHERE id=$accountId AND type=$($settings.AdminType);"
    if ($deleteChars -eq "y" -or $deleteChars -eq "Y") {
        $query = "DELETE FROM players WHERE account_id=$accountId; DELETE FROM accounts WHERE id=$accountId AND type=$($settings.AdminType);"
    }
    
    if (Invoke-MySQLQuery $query) {
        Write-SuccessMsg "Admin '$name' deleted successfully!"
        return $true
    }
    else {
        Write-ErrorMsg "Error deleting admin!"
        return $false
    }
}

function ChangePassword {
    param([string]$name, [string]$newPassword)
    
    if ([string]::IsNullOrWhiteSpace($name) -or [string]::IsNullOrWhiteSpace($newPassword)) {
        Write-ErrorMsg "Usage: admin-manage change-password <name> <new_password>"
        return $false
    }
    
    if (-not (Test-PasswordValid $newPassword $name)) {
        return $false
    }
    
    if (-not (Test-DatabaseConnection)) {
        return $false
    }
    
    $settings = Get-MySQLSettings
    $check_query = "SELECT id FROM accounts WHERE name='$name' AND type=$($settings.AdminType);"
    $accountId = Invoke-MySQLQuery $check_query | Select-Object -Last 1
    
    if ([string]::IsNullOrWhiteSpace($accountId) -or $accountId -eq "id") {
        Write-ErrorMsg "Admin '$name' not found!"
        return $false
    }
    
    $passwordHash = Get-SHA1Hash $newPassword
    
    $query = "UPDATE accounts SET password='$passwordHash' WHERE id=$accountId AND type=$($settings.AdminType);"
    
    if (Invoke-MySQLQuery $query) {
        Write-SuccessMsg "Password for '$name' changed successfully!"
        Write-WarnMsg "Keep the new password in a safe place!"
        return $true
    }
    else {
        Write-ErrorMsg "Error changing password!"
        return $false
    }
}

function ListAdmins {
    if (-not (Test-DatabaseConnection)) {
        return $false
    }
    
    $settings = Get-MySQLSettings
    Write-InfoMsg "Registered admins:"
    Write-Host ""
    
    $query = "SELECT id, name, type, email, creation FROM accounts WHERE type=$($settings.AdminType) ORDER BY id;"
    $result = Invoke-MySQLQuery $query
    
    if ($result) {
        $result | ForEach-Object { Write-Host $_ }
    }
    
    Write-Host ""
}

function ShowInfo {
    param([string]$name)
    
    if ([string]::IsNullOrWhiteSpace($name)) {
        Write-ErrorMsg "Usage: admin-manage info <name>"
        return $false
    }
    
    if (-not (Test-DatabaseConnection)) {
        return $false
    }
    
    $settings = Get-MySQLSettings
    $query = "SELECT id, name, type, email, creation FROM accounts WHERE name='$name' AND type=$($settings.AdminType);"
    $result = Invoke-MySQLQuery $query
    
    if ($result) {
        Write-InfoMsg "Information for '$name':"
        $result | ForEach-Object { Write-Host $_ }
        return $true
    }
    else {
        Write-ErrorMsg "Admin '$name' not found!"
        return $false
    }
}

function ShowHelp {
    $settings = Get-MySQLSettings
    
    Write-Host ""
    Write-Host "================================================" -ForegroundColor Cyan
    Write-Host "   OTServer Admin Management (Windows) - v1.0" -ForegroundColor Cyan
    Write-Host "================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "AVAILABLE COMMANDS:" -ForegroundColor Green
    Write-Host ""
    Write-Host "  create <name> <password> [email]"
    Write-Host "    Create new admin account"
    Write-Host "    Example: .\admin-manage.ps1 create godadmin MinhaSenh@123 admin@example.com"
    Write-Host ""
    Write-Host "  delete <name>"
    Write-Host "    Delete admin account"
    Write-Host "    Example: .\admin-manage.ps1 delete godadmin"
    Write-Host ""
    Write-Host "  change-password <name> <new_password>"
    Write-Host "    Change admin password"
    Write-Host "    Example: .\admin-manage.ps1 change-password godadmin NovaSenh@456"
    Write-Host ""
    Write-Host "  list"
    Write-Host "    List all admins"
    Write-Host "    Example: .\admin-manage.ps1 list"
    Write-Host ""
    Write-Host "  info <name>"
    Write-Host "    Show admin information"
    Write-Host "    Example: .\admin-manage.ps1 info godadmin"
    Write-Host ""
    Write-Host "PASSWORD REQUIREMENTS:" -ForegroundColor Yellow
    Write-Host "  - Minimum 10 characters"
    Write-Host "  - Cannot contain account name"
    Write-Host ""
    Write-Host "NAME REQUIREMENTS:" -ForegroundColor Yellow
    Write-Host "  - 3-32 characters"
    Write-Host "  - Only letters, numbers and underscore"
    Write-Host ""
    Write-Host "CURRENT CONFIGURATION:" -ForegroundColor Cyan
    Write-Host "  MYSQL_HOST=$($settings.Host)"
    Write-Host "  MYSQL_DATABASE=$($settings.Database)"
    Write-Host "  MYSQL_USER=$($settings.User)"
    Write-Host "  ADMIN_TYPE=$($settings.AdminType)"
    Write-Host ""
}

Load-Environment

switch ($Command.ToLower()) {
    "create" {
        CreateAdmin $Name $Password $Email
    }
    "delete" {
        DeleteAdmin $Name
    }
    "change-password" {
        ChangePassword $Name $Password
    }
    "list" {
        ListAdmins
    }
    "info" {
        ShowInfo $Name
    }
    "help" {
        ShowHelp
    }
    "--help" {
        ShowHelp
    }
    "-h" {
        ShowHelp
    }
    default {
        Write-ErrorMsg "Unknown command: $Command"
        Write-Host ""
        Write-Host "Use '.\admin-manage.ps1 help' to see available commands" -ForegroundColor Yellow
    }
}
