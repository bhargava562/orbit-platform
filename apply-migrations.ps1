[CmdletBinding()]
param(
    [string]$Container = "",
    [string]$DbUser = "",
    [string]$DbName = "",
    [string]$MigrationDir = (Join-Path $PSScriptRoot "..\apps\api\src\main\resources\db\migration")
)

$ErrorActionPreference = "Stop"

# Load local .env values (ignored by git) if present.
$envFile = Join-Path $PSScriptRoot "..\.env"
$envMap = @{}
if (Test-Path -Path $envFile -PathType Leaf) {
    Get-Content -Path $envFile | ForEach-Object {
        $line = $_.Trim()
        if (-not $line -or $line.StartsWith("#")) { return }
        $parts = $line -split "=", 2
        if ($parts.Count -eq 2) {
            $key = $parts[0].Trim()
            $val = $parts[1].Trim()
            if (($val.StartsWith('"') -and $val.EndsWith('"')) -or ($val.StartsWith("'") -and $val.EndsWith("'"))) {
                $val = $val.Substring(1, $val.Length - 2)
            }
            $envMap[$key] = $val
        }
    }
}

if (-not $Container) {
    $Container = if ($envMap["POSTGRES_CONTAINER"]) { $envMap["POSTGRES_CONTAINER"] } else { "orbit-postgres" }
}
if (-not $DbUser) {
    $DbUser = if ($envMap["POSTGRES_USER"]) { $envMap["POSTGRES_USER"] } else { "orbit_user" }
}
if (-not $DbName) {
    $DbName = if ($envMap["POSTGRES_DB"]) { $envMap["POSTGRES_DB"] } else { "orbit" }
}

if (-not (Test-Path -Path $MigrationDir -PathType Container)) {
    throw "Migration directory not found: $MigrationDir"
}

$files = Get-ChildItem -Path $MigrationDir -Filter "*.sql" -File | Sort-Object Name

if (-not $files) {
    throw "No .sql migration files found in $MigrationDir"
}

# Verify the target container is running before piping SQL.
$running = docker ps --filter "name=^/${Container}$" --filter "status=running" --format "{{.Names}}"
if ($running -ne $Container) {
    throw "Container '$Container' is not running. Start it first (e.g. docker compose up -d)."
}

foreach ($file in $files) {
    Write-Host "Applying $($file.Name)..."
    $sql = Get-Content -Raw -Encoding UTF8 $file.FullName
    $sql | docker exec -i $Container psql -v ON_ERROR_STOP=1 -U $DbUser -d $DbName
    if ($LASTEXITCODE -ne 0) {
        throw "psql failed while applying $($file.Name) (exit code $LASTEXITCODE)."
    }
}

Write-Host "All $($files.Count) migration(s) applied cleanly."