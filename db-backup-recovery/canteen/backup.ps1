# Backs up the Campus Canteen database (canteen_db) with pg_dump custom format.
# Reads connection details from .env in the repository root. The password is
# never printed. Output goes OUTSIDE the repository.
# Usage: powershell -NoProfile -File db-backup-recovery\canteen\backup.ps1 -BackupDir "D:\canteen-backups"
param([Parameter(Mandatory)][string]$BackupDir, [int]$KeepDays = 14)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$cfg = @{}
Get-Content (Join-Path $root ".env") | Where-Object { $_ -and $_ -notmatch '^\s*#' } | ForEach-Object {
    $i = $_.IndexOf("="); if ($i -gt 0) { $cfg[$_.Substring(0,$i)] = $_.Substring($i+1) } }
$db   = if ($cfg.DB_NAME) { $cfg.DB_NAME } else { "canteen_db" }
$hostName = if ($cfg.DB_HOST) { $cfg.DB_HOST } else { "localhost" }
$port = if ($cfg.DB_PORT) { $cfg.DB_PORT } else { "5432" }
$user = if ($cfg.DB_ADMIN_USER) { $cfg.DB_ADMIN_USER } else { "canteen_admin" }
if (-not $cfg.DB_ADMIN_PASSWORD) { throw "DB_ADMIN_PASSWORD is empty in .env" }
$full = [IO.Path]::GetFullPath($BackupDir)
if ($full.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) { throw "BackupDir must be outside the repository." }
New-Item -ItemType Directory -Force -Path $full | Out-Null
$file = Join-Path $full ("{0}_{1}.dump" -f $db, (Get-Date -Format "yyyyMMdd-HHmmss"))
$env:PGPASSWORD = $cfg.DB_ADMIN_PASSWORD
try {
    & pg_dump -h $hostName -p $port -U $user -d $db -Fc -f $file
    if ($LASTEXITCODE -ne 0) { if (Test-Path $file) { Remove-Item $file }; throw "pg_dump failed with exit code $LASTEXITCODE" }
    & pg_restore --list $file | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Backup file failed verification" }
    Get-ChildItem $full -Filter "${db}_*.dump" | Where-Object LastWriteTime -lt (Get-Date).AddDays(-$KeepDays) | Remove-Item
    Write-Host "Backup OK: $file ($((Get-Item $file).Length) bytes)"
} finally { Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue }
