param([switch]$Rebuild)
$ErrorActionPreference = "Stop"
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (Test-Path (Join-Path $repo ".cache/deployment/state.local.json")) { throw "A deployment is already running or has saved state. Run scripts/common/status.ps1 or scripts/common/stop-all.ps1 first." }
& (Join-Path $PSScriptRoot "setup-local.ps1") -SkipBuild
if ($Rebuild -or -not (Test-Path (Join-Path $repo "apps/web/dist/index.html")) -or -not (Test-Path (Join-Path $repo "apps/admin/dist/index.html")) -or -not (Test-Path (Join-Path $repo "services/backend/target/thuyet-minh-backend.jar"))) {
    & (Join-Path $PSScriptRoot "../build/build-all.ps1")
}
& (Join-Path $PSScriptRoot "../common/start-all.ps1") -Mode Local
