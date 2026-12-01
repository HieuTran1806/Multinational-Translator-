param([switch]$InstallDependencies, [switch]$RunTests)
$ErrorActionPreference = "Stop"
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
function Invoke-Checked {
    param([string]$Command, [string[]]$Arguments)
    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Command failed with exit code $LASTEXITCODE" }
}
Push-Location $repo
try {
    foreach ($app in @("web", "admin")) {
        Push-Location (Join-Path $repo "apps/$app")
        try {
            if ($InstallDependencies -or -not (Test-Path "node_modules")) {
                Invoke-Checked "npm.cmd" @("ci")
            }
            $env:VITE_USE_MOCK = "false"
            if ($app -eq "web") { $env:VITE_API_BASE_URL = "" }
            else { $env:VITE_API_BASE_URL = "http://127.0.0.1:18081" }
            # PowerShell 5 may remove an empty environment variable. Use an absolute
            # build-time override via a temporary production-local env file for User.
            $envPath = Join-Path (Get-Location) ".env.production.local"
            $hadFile = Test-Path $envPath
            $oldBytes = if ($hadFile) { [IO.File]::ReadAllBytes($envPath) } else { $null }
            try {
                $base = if ($app -eq "web") { "" } else { "http://127.0.0.1:18081" }
                [IO.File]::WriteAllText($envPath, "VITE_API_BASE_URL=$base`nVITE_USE_MOCK=false`n")
                if ($RunTests) {
                    Invoke-Checked "npm.cmd" @("run","lint")
                    Invoke-Checked "npm.cmd" @("test")
                }
                Invoke-Checked "npm.cmd" @("run","build")
            } finally {
                if ($hadFile) { [IO.File]::WriteAllBytes($envPath, $oldBytes) }
                else { Remove-Item $envPath -ErrorAction SilentlyContinue }
            }
        } finally { Pop-Location }
    }
    Push-Location (Join-Path $repo "services/backend")
    try {
        $mavenArgs = @("-B","package")
        if (-not $RunTests) { $mavenArgs += "-DskipTests" }
        Invoke-Checked ".\mvnw.cmd" $mavenArgs
    } finally { Pop-Location }
    Write-Output "[OK] All builds completed."
} finally {
    Pop-Location
    Remove-Item Env:VITE_API_BASE_URL,Env:VITE_USE_MOCK -ErrorAction SilentlyContinue
}
