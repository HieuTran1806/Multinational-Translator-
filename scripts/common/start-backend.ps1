param([Parameter(Mandatory=$true)][string]$PublicUrl, [ValidateSet("Cloud","Local")][string]$Mode = "Cloud", [ValidateRange(1024,65535)][int]$BackendPort = 18081)
$ErrorActionPreference = "Stop"
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if ($Mode -eq "Local") {
    . (Join-Path $PSScriptRoot "../local/local-db-env.ps1")
    if (-not (Test-Path $pgPasswordFile)) { throw "Run start-local-db.ps1 first" }
    $env:DB_URL = "jdbc:postgresql://127.0.0.1:$pgPort/$pgDb"
    $env:DB_USERNAME = $pgUser
    $env:DB_PASSWORD = [IO.File]::ReadAllText($pgPasswordFile).Trim()
    $env:SPRING_PROFILES_ACTIVE = "dev"
    $env:SPRING_FLYWAY_ENABLED = "true"
    $env:SPRING_FLYWAY_LOCATIONS = "classpath:db/migration,classpath:db/demo"
    $env:APP_STORAGE_PROVIDER = "local"
    $env:APP_STORAGE_LOCAL_ROOT = Join-Path $localRoot "media"
    $env:APP_TTS_PROVIDER = "none"
    $env:APP_TTS_WORKER_ENABLED = "false"
    $adminPasswordFile = Join-Path $localRoot "superadmin-password.txt"
    if (-not (Test-Path $adminPasswordFile)) {
        $bytes = New-Object byte[] 24
        $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
        try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
        [IO.File]::WriteAllText($adminPasswordFile,[Convert]::ToBase64String($bytes))
    }
    $env:APP_BOOTSTRAP_ADMIN_ENABLED = "true"
    $env:APP_BOOTSTRAP_ADMIN_USERNAME = "superadmin"
    $env:APP_BOOTSTRAP_ADMIN_ROLE = "SUPER_ADMIN"
    $env:APP_BOOTSTRAP_ADMIN_PASSWORD = [IO.File]::ReadAllText($adminPasswordFile).Trim()
} else {
. (Join-Path $PSScriptRoot "../cloud/import-local-env.ps1")
if (-not $env:DATABASE_URL) { throw "DATABASE_URL missing" }
$uri = [Uri]::new($env:DATABASE_URL)
if ($uri.Scheme -ne "postgresql") { throw "Expected postgresql URI" }
$parts = $uri.UserInfo -split ":",2
if ($parts.Count -ne 2) { throw "Database credentials missing" }
$env:DB_USERNAME = [Uri]::UnescapeDataString($parts[0])
$env:DB_PASSWORD = [Uri]::UnescapeDataString($parts[1])
$query = @($uri.Query.TrimStart("?") -split "&" | Where-Object { $_ -and $_ -notmatch "^channel_binding=" })
if (-not ($query -match "^sslmode=")) { $query += "sslmode=require" }
$env:DB_URL = "jdbc:postgresql://$($uri.Authority)$($uri.AbsolutePath)?$($query -join '&')"
$env:SPRING_PROFILES_ACTIVE = "local-neon"
# Do not apply migrations automatically to the existing production database.
$env:SPRING_FLYWAY_ENABLED = "false"
}
$env:PORT = "$BackendPort"
$env:SERVER_ADDRESS = "127.0.0.1"
$env:APP_ACCESS_ACTIVATION_URL = $PublicUrl.TrimEnd("/") + "/activate"
$env:APP_CORS_ALLOWED_ORIGINS = "http://localhost:5173,http://127.0.0.1:5173,$($PublicUrl.TrimEnd('/'))"
Set-Location (Join-Path $repo "services/backend")
$jar = Join-Path (Get-Location) "target/thuyet-minh-backend.jar"
if (-not (Test-Path $jar)) { throw "Backend JAR missing; run build-all.ps1" }
& java.exe -jar $jar
exit $LASTEXITCODE
