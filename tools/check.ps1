$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$stylua = Join-Path $projectRoot '.tools/stylua/stylua.exe'
$rojo = Join-Path $projectRoot '.tools/rojo/rojo.exe'
$lune = Join-Path $projectRoot '.tools/lune/lune.exe'

if (!(Test-Path -LiteralPath $stylua) -or !(Test-Path -LiteralPath $rojo) -or !(Test-Path -LiteralPath $lune)) {
    throw 'Missing tools. Run tools/setup.ps1 first.'
}

Push-Location $projectRoot
try {
    & $stylua --check src tools tests
    if ($LASTEXITCODE -ne 0) { throw 'Luau format/syntax check failed.' }
    & $lune run tests/run
    if ($LASTEXITCODE -ne 0) { throw 'Gameplay unit tests failed.' }
    New-Item -ItemType Directory -Path 'build' -Force | Out-Null
    & $rojo build default.project.json --output build/grasslands.rbxlx
    if ($LASTEXITCODE -ne 0) { throw 'Rojo build failed.' }
    & $rojo build default.project.json --output build/GrasslandsClassProject.rbxl
    if ($LASTEXITCODE -ne 0) { throw 'Binary release build failed.' }
    Write-Host 'Build, format and gameplay tests passed. Open build/GrasslandsClassProject.rbxl in Roblox Studio. Python structural checks run in CI.'
} finally {
    Pop-Location
}
