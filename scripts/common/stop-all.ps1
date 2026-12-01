$ErrorActionPreference = "Stop"
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$state = Join-Path $repo ".cache/deployment/state.local.json"
if (-not (Test-Path $state)) { Write-Output "No deployment state"; return }
$data = Get-Content $state -Raw | ConvertFrom-Json
foreach ($entry in @($data.processes)) {
    $p = Get-Process -Id $entry.id -ErrorAction SilentlyContinue
    if ($p -and $p.ProcessName -eq $entry.name -and $p.StartTime.ToUniversalTime().ToString("o") -eq $entry.started) {
        & taskkill.exe /PID $p.Id /T /F | Out-Null
    }
}
if ($data.mode -eq "Local") { & (Join-Path $PSScriptRoot "../local/stop-local-db.ps1") }
Remove-Item $state
Write-Output "[OK] Deployment stopped"
