param([ValidateSet("Cloud","Local")][string]$Mode = "Cloud")
$ErrorActionPreference = "Stop"
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$runtime = Join-Path $repo ".cache/deployment"
New-Item -ItemType Directory -Force -Path $runtime | Out-Null
$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User") + ";" + $env:Path
$env:TRANSLATOR_WEB_DIST = (Join-Path $repo "apps/web/dist").Replace("\","/")
$env:TRANSLATOR_ADMIN_DIST = (Join-Path $repo "apps/admin/dist").Replace("\","/")
foreach ($app in @($env:TRANSLATOR_WEB_DIST,$env:TRANSLATOR_ADMIN_DIST)) {
    if (-not (Test-Path (Join-Path $app "index.html"))) { throw "Build missing: $app" }
}
$state = Join-Path $runtime "state.local.json"
if (Test-Path $state) { throw "Deployment state already exists. Run stop-all.ps1 before restarting." }
foreach ($port in @(5173,8088,18081)) {
    if (Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue) { throw "Port $port is in use" }
}
$caddy = (Get-Command caddy.exe -ErrorAction Stop).Source
$tunnel = (Get-Command cloudflared.exe -ErrorAction Stop).Source
$config = Join-Path $repo "infra/Caddyfile"
& $caddy validate --config $config --adapter caddyfile
if ($LASTEXITCODE -ne 0) { throw "Invalid Caddy configuration" }
$started = @()
function Save-State {
    [pscustomobject]@{ processes = @($started | ForEach-Object { @{ id=$_.Id; name=$_.ProcessName; started=$_.StartTime.ToUniversalTime().ToString("o") } }); publicUrl=$publicUrl; mode=$Mode } |
        ConvertTo-Json -Depth 5 | Set-Content -Encoding UTF8 $state
}
function Start-Logged([string]$exe,[string]$arguments,[string]$name) {
    $p = Start-Process -FilePath $exe -ArgumentList $arguments -WorkingDirectory $repo -RedirectStandardOutput (Join-Path $runtime "$name.out.log") -RedirectStandardError (Join-Path $runtime "$name.err.log") -WindowStyle Hidden -PassThru
    return $p
}
$publicUrl = ""
try {
    if ($Mode -eq "Local") { & (Join-Path $PSScriptRoot "../local/start-local-db.ps1"); Save-State }
    $p = Start-Logged $caddy "run --config `"$config`" --adapter caddyfile" "caddy"
    $started += $p; Save-State
    $p = Start-Logged $tunnel "tunnel --url http://127.0.0.1:8088 --no-autoupdate" "tunnel"
    $started += $p; Save-State
    for ($i=0; $i -lt 60; $i++) {
        $log = Get-Content (Join-Path $runtime "tunnel.err.log") -Raw -ErrorAction SilentlyContinue
        if ($log -match "https://[a-z0-9-]+\.trycloudflare\.com") { $publicUrl = $Matches[0]; break }
        if ($p.HasExited) { throw "Tunnel exited; see logs" }
        Start-Sleep -Seconds 1
    }
    if (-not $publicUrl) { throw "Cloudflare did not return a public URL" }
    Save-State
    Write-Output "[OK] Public URL: $publicUrl"
    $backendScript = Join-Path $PSScriptRoot "start-backend.ps1"
    $p = Start-Logged "powershell.exe" "-NoProfile -ExecutionPolicy Bypass -File `"$backendScript`" -PublicUrl `"$publicUrl`" -Mode $Mode" "backend"
    $started += $p; Save-State
    $ready = $false
    for ($i=0; $i -lt 90; $i++) {
        if ($p.HasExited) { throw "Backend exited; see logs" }
        try {
            $health = Invoke-RestMethod "http://127.0.0.1:18081/actuator/health" -TimeoutSec 3
            if ($health.status -eq "UP") { $ready = $true; break }
        } catch {}
        Start-Sleep -Seconds 1
    }
    if (-not $ready) { throw "Backend health check timed out" }
    Write-Output "[OK] Backend UP ($Mode)"
    Write-Output "Web User : $publicUrl"
    Write-Output "Web Admin: http://127.0.0.1:5173"
    Write-Output "QR base  : $publicUrl/activate"
} catch {
    Write-Warning $_
    & (Join-Path $PSScriptRoot "stop-all.ps1")
    throw
}
