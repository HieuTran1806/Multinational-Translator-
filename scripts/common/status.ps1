$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$state = Join-Path $repo ".cache/deployment/state.local.json"
if (-not (Test-Path $state)) { Write-Output "Not running"; return }
$data = Get-Content $state -Raw | ConvertFrom-Json
Write-Output "Mode: $(if ($data.mode) { $data.mode } else { 'Cloud' })"
Write-Output "Web User: $($data.publicUrl)"
Write-Output "Web Admin: http://127.0.0.1:5173"
foreach ($entry in @($data.processes)) {
    $p = Get-Process -Id $entry.id -ErrorAction SilentlyContinue
    $alive = $p -and $p.ProcessName -eq $entry.name -and $p.StartTime.ToUniversalTime().ToString("o") -eq $entry.started
    Write-Output "$($entry.name) ($($entry.id)): $alive"
}
try { Invoke-RestMethod "http://127.0.0.1:18081/actuator/health" -TimeoutSec 5 | ConvertTo-Json -Compress } catch { Write-Warning "Backend health unavailable" }
