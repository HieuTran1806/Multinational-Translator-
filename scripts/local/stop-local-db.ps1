$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "local-db-env.ps1")
$pgCtl = Join-Path $pgBin "pg_ctl.exe"
if (-not (Test-Path (Join-Path $pgData "PG_VERSION")) -or -not (Test-Path $pgCtl)) { Write-Output "Local DB not initialized"; return }
& $pgCtl status -D $pgData *> $null
if ($LASTEXITCODE -eq 0) {
    & $pgCtl stop -D $pgData -m fast -w -t 60
    if ($LASTEXITCODE -ne 0) { throw "PostgreSQL stop failed" }
}
Write-Output "[OK] Local database stopped; data preserved"
