# Creates a mod in Mods/<Name>/. Asks for whatever isn't given.
param([string]$Name, [string]$Author, [string]$Description, [ValidateSet('yes', 'no')][string]$Code)
$ErrorActionPreference = 'Stop'

if (-not $Name) { $Name = (Read-Host 'Mod name').Trim() }
if (-not $Author) { $Author = (Read-Host 'Author').Trim() }
if (-not $Description) { $Description = (Read-Host 'What it does').Trim() }
if (-not $Code) { $Code = if ((Read-Host 'With C# code? (y/N)') -match '^\s*y') { 'yes' } else { 'no' } }

# The folder, project and namespace: the name, as far as C# allows.
$project = ((Get-Culture).TextInfo.ToTitleCase($Name) -replace '[^A-Za-z0-9_]', '')
if ($project -notmatch '^[A-Za-z_]') { $project = "Mod$project" }
$idAuthor = ($Author -replace '[^A-Za-z0-9_]', '').ToLowerInvariant()
if (-not $idAuthor) { $idAuthor = 'me' }

$folder = Join-Path (Split-Path $PSScriptRoot -Parent) "Mods/$project"
if (Test-Path $folder) { Write-Host "$folder already exists."; exit 1 }
New-Item -ItemType Directory -Force $folder | Out-Null

$utf8 = New-Object System.Text.UTF8Encoding $false
function Write-ModFile([string]$file, [string]$text) {
    [IO.File]::WriteAllText((Join-Path $folder $file), $text.Replace("`r`n", "`n") + "`n", $utf8)
}

$manifest = [ordered]@{
    Id = "$idAuthor.$($project.ToLowerInvariant())"
    Name = $Name
    Version = '1.0.0'
    Author = $Author
    Description = $Description
}
if ($Code -eq 'yes') { $manifest.DllName = "$project.dll" }
$manifest.RequiredGameVersion = ''
Write-ModFile 'manifest.json' ($manifest | ConvertTo-Json)

if ($Code -eq 'yes') {
    Write-ModFile "$project.csproj" @"
<Project Sdk="Microsoft.NET.Sdk">
  <!-- The game's assemblies and what goes into the finished mod come from ModKit/Directory.Build.props and .targets. -->
</Project>
"@
    Write-ModFile "${project}Mod.cs" @"
using Game.Contracts.Utils;
using Game.GodotProject.Scripts.DI;
using Game.GodotProject.Scripts.Mods;
using Godot;
using HarmonyLib;

namespace $project;

public class ${project}Mod : Mod {
	[Inject] private IGameLogger<${project}Mod> _logger = null!;

	protected override void OnActivated() {
		_logger.LogInfo(`$"{Manifest.Name} {Manifest.Version} is on");
	}
}
"@
}
Write-Host "Created $folder"
