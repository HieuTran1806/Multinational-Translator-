$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "local-db-env.ps1")
& (Join-Path $PSScriptRoot "install-local-postgres.ps1")
New-Item -ItemType Directory -Force -Path $localRoot | Out-Null
$pgCtl = Join-Path $pgBin "pg_ctl.exe"
$initDb = Join-Path $pgBin "initdb.exe"
$psql = Join-Path $pgBin "psql.exe"
$createdb = Join-Path $pgBin "createdb.exe"
$versionFile = Join-Path $pgData "PG_VERSION"
if ((Test-Path $versionFile) -and -not (Test-Path $pgPasswordFile)) { throw "Existing database password file missing. Restore it from backup; no reset attempted." }
if (-not (Test-Path $pgPasswordFile)) {
    $bytes = New-Object byte[] 32
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    [IO.File]::WriteAllText($pgPasswordFile, [Convert]::ToBase64String($bytes))
}
if (-not (Test-Path $versionFile)) {
    if ((Test-Path $pgData) -and (Get-ChildItem $pgData -Force | Select-Object -First 1)) { throw "PostgreSQL data directory is not empty and lacks PG_VERSION; inspect manually." }
    & $initDb -D $pgData -U $pgUser --encoding=UTF8 --no-locale --auth=scram-sha-256 "--pwfile=$pgPasswordFile"
    if ($LASTEXITCODE -ne 0) { throw "initdb failed" }
}
if ((Get-Content $versionFile -Raw).Trim() -ne "18") { throw "Incompatible PostgreSQL major version. Restore with matching binaries or pg_dump." }
& $pgCtl status -D $pgData *> $null
$running = $LASTEXITCODE -eq 0
if (-not $running) {
    if (Get-NetTCPConnection -State Listen -LocalPort $pgPort -ErrorAction SilentlyContinue) { throw "Port $pgPort already in use; refusing to connect to another database." }
    & $pgCtl start -D $pgData -l (Join-Path $localRoot "postgres.log") -o "-h 127.0.0.1 -p $pgPort" -w -t 60
    if ($LASTEXITCODE -ne 0) { throw "PostgreSQL failed to start; check local-data/postgres.log" }
}
$previous = $env:PGPASSWORD
try {
    $env:PGPASSWORD = [IO.File]::ReadAllText($pgPasswordFile).Trim()
    $common = @("-h","127.0.0.1","-p","$pgPort","-U",$pgUser,"-w")
    $exists = & $psql @common -d postgres -X -At -v ON_ERROR_STOP=1 -c "SELECT 1 FROM pg_database WHERE datname = 'thuyetminh'"
    if ($LASTEXITCODE -ne 0) { throw "Local DB connection failed" }
    if ($exists -ne "1") {
        & $createdb @common $pgDb
        if ($LASTEXITCODE -ne 0) { throw "Could not create local database" }
    }
} finally { $env:PGPASSWORD = $previous }
Write-Output "[OK] PostgreSQL 127.0.0.1:$pgPort/$pgDb"
