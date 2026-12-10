$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
Push-Location $projectRoot
try {
    New-Item -ItemType Directory -Path release -Force | Out-Null
    & .tools/rojo/rojo.exe build default.project.json --output release/GrasslandsClassProject.rbxl
    if ($LASTEXITCODE -ne 0) { throw 'Release build failed.' }
    $revision = git rev-parse HEAD
    if ($LASTEXITCODE -ne 0) { throw 'Cannot identify source revision.' }
    $file = Get-Item -LiteralPath release/GrasslandsClassProject.rbxl
    $digest = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    [ordered]@{
        file = 'GrasslandsClassProject.rbxl'
        sourceRevision = $revision.Trim()
        builder = 'Rojo 7.7.1'
        sha256 = $digest
        bytes = $file.Length
        note = 'Built from repository sources; CI independently rebuilds and compares the binary. No test overlays or original-game scripts included.'
    } | ConvertTo-Json | Set-Content -LiteralPath release/manifest.json -Encoding utf8
    Write-Host "Built final place: $($file.Length) bytes, SHA-256 $digest"
} finally {
    Pop-Location
}
