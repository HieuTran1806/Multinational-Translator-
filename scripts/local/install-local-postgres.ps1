$ErrorActionPreference = "Stop"
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$cache = Join-Path $repo ".cache/postgresql"
$runtime = Join-Path $cache "18.7"
$bin = Join-Path $runtime "pgsql/bin"
if (Test-Path (Join-Path $bin "pg_ctl.exe")) { Write-Output "[OK] PostgreSQL portable available"; return }
if (-not [Environment]::Is64BitOperatingSystem) { throw "Windows x64 required" }
New-Item -ItemType Directory -Force -Path $cache | Out-Null
$url = "https://get.enterprisedb.com/postgresql/postgresql-18.7-1-windows-x64-binaries.zip"
$zip = Join-Path $cache "postgresql-18.7-windows-x64.zip"
$expected = "ead0bbc27fb678fa24dcf86b738981323042abd073c744103bf7f3aed23f9a33"
if (-not (Test-Path $zip) -or (Get-FileHash $zip -Algorithm SHA256).Hash -ne $expected) {
    Write-Output "Downloading PostgreSQL 18.7 portable binaries..."
    & curl.exe --fail --location --retry 2 --output "$zip.part" $url
    if ($LASTEXITCODE -ne 0) { throw "PostgreSQL download failed" }
    if ((Get-FileHash "$zip.part" -Algorithm SHA256).Hash -ne $expected) { throw "PostgreSQL SHA256 mismatch" }
    Move-Item "$zip.part" $zip -Force
}
Write-Output "Extracting PostgreSQL..."
New-Item -ItemType Directory -Force -Path $runtime | Out-Null
& tar.exe -xf $zip -C $runtime
if ($LASTEXITCODE -ne 0 -or -not (Test-Path (Join-Path $bin "pg_ctl.exe"))) { throw "PostgreSQL extraction failed" }
& (Join-Path $bin "postgres.exe") --version
if ($LASTEXITCODE -ne 0) { throw "PostgreSQL runtime unavailable (check VC++ runtime)" }
Write-Output "[OK] PostgreSQL portable installed"
