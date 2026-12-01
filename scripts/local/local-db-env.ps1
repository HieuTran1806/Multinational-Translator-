# Dot-source to configure only the portable database. Never imports cloud credentials.
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$localRoot = Join-Path $repo "local-data"
$pgData = Join-Path $localRoot "postgres"
$pgBin = Join-Path $repo ".cache/postgresql/18.7/pgsql/bin"
$pgPort = 15432
$pgUser = "translator"
$pgDb = "thuyetminh"
$pgPasswordFile = Join-Path $localRoot "postgres-password.txt"
