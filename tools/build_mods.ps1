# Puts every mod in Mods/ (or the named ones) into dist/<Name>/, finished: ready for the game's mods folder.
param([string[]]$Name, [string]$Configuration = 'Release')
$ErrorActionPreference = 'Stop'
$kit = Split-Path $PSScriptRoot -Parent
$dist = Join-Path $kit 'dist'
$failed = @()

$mods = @(Get-ChildItem (Join-Path $kit 'Mods') -Directory | Where-Object {
    (Test-Path (Join-Path $_.FullName 'manifest.json')) -and (-not $Name -or $Name -contains $_.Name)
})
if (-not $mods) { Write-Host 'No mods to build in Mods\.' }

foreach ($mod in $mods) {
    $target = Join-Path $dist $mod.Name
    # So that no file of an older build stays in the mod.
    if (Test-Path $target) { Remove-Item $target -Recurse -Force }

    $project = Get-ChildItem $mod.FullName -Filter *.csproj | Select-Object -First 1
    if ($project) {
        $output = Join-Path $mod.FullName 'bin/dist'
        if (Test-Path $output) { Remove-Item $output -Recurse -Force }
        dotnet build $project.FullName -c $Configuration -o $output --nologo -v quiet
        if ($LASTEXITCODE -ne 0) { $failed += $mod.Name; continue }
        Copy-Item $output $target -Recurse
    } else {
        # A mod without code is finished as it is.
        Copy-Item $mod.FullName $target -Recurse
    }
    Write-Host "Built $($mod.Name)"
}
if ($failed) { Write-Host "Failed: $($failed -join ', ')"; exit 1 }
