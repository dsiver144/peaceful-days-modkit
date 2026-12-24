# Copies the mods in dist/ into the game's mods folder.
param([string]$ModsFolder = (Join-Path $env:APPDATA 'Peaceful Days Game\mods'))
$ErrorActionPreference = 'Stop'
$dist = Join-Path (Split-Path $PSScriptRoot -Parent) 'dist'

$mods = @(if (Test-Path $dist) { Get-ChildItem $dist -Directory })
if (-not $mods) { Write-Host 'Nothing to install. Run build_mods.bat first.'; exit 1 }

foreach ($mod in $mods) {
    $target = Join-Path $ModsFolder $mod.Name
    New-Item -ItemType Directory -Force $target | Out-Null
    # The parts an older version may have more of. Files the mod itself saved in its folder stay.
    foreach ($part in 'pack', 'data', "$($mod.Name).zip") {
        $old = Join-Path $target $part
        if (Test-Path $old) { Remove-Item $old -Recurse -Force }
    }
    Copy-Item (Join-Path $mod.FullName '*') $target -Recurse -Force
    Write-Host "Installed $($mod.Name)"
}
Write-Host "In $ModsFolder. Restart the game to load them."
