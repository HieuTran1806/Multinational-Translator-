param([switch]$SkipBuild)
$ErrorActionPreference = "Stop"
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
function Refresh-Path {
    $env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User") + ";" + $env:Path
}
function Ensure-Tool([string]$command,[string]$package) {
    if (Get-Command $command -ErrorAction SilentlyContinue) { return }
    if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) { throw "Install $package manually (winget unavailable)" }
    & winget.exe install --id $package -e --accept-package-agreements --accept-source-agreements --disable-interactivity
    if ($LASTEXITCODE -ne 0) { throw "Installation failed: $package" }
    Refresh-Path
    if (-not (Get-Command $command -ErrorAction SilentlyContinue)) { throw "Restart PowerShell after installing $package, then rerun setup-local.ps1" }
}
Refresh-Path
Ensure-Tool "node.exe" "OpenJS.NodeJS.LTS"
Ensure-Tool "java.exe" "EclipseAdoptium.Temurin.21.JDK"
Ensure-Tool "caddy.exe" "CaddyServer.Caddy"
Ensure-Tool "cloudflared.exe" "Cloudflare.cloudflared"
$nodeVersion = [version]((& node.exe --version).TrimStart("v"))
if ($nodeVersion -lt [version]"22.12.0") { throw "Node.js 22.12+ required; upgrade Node and rerun" }
$javac = Get-Command javac.exe -ErrorAction SilentlyContinue
if (-not $javac) { throw "A JDK (not just JRE) is required" }
$javaVersion = (& cmd.exe /d /c "java -version 2>&1") -join " "
if ($javaVersion -notmatch 'version "(\d+)') { throw "Could not determine Java version" }
if ([int]$Matches[1] -lt 21) { throw "JDK 21+ required" }
$jdkHome = Split-Path (Split-Path $javac.Source -Parent) -Parent
if (Test-Path (Join-Path $jdkHome "bin/java.exe")) { $env:JAVA_HOME = $jdkHome }
& (Join-Path $PSScriptRoot "install-local-postgres.ps1")
if (-not $SkipBuild) { & (Join-Path $PSScriptRoot "../build/build-all.ps1") -InstallDependencies }
Write-Output "[OK] Setup complete. Run scripts/common/start-all.ps1 -Mode Local"
