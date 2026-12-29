# MIT. Install the update hook only for the chosen mpv directory.
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory = $true)][string]$PlayerDir,
    [switch]$Replace
)
$ErrorActionPreference = 'Stop'
# Use the utilities shipped with this host, even when launched from PowerShell 7.
Import-Module "$PSHOME/Modules/Microsoft.PowerShell.Utility/Microsoft.PowerShell.Utility.psd1" -Scope Local
$PlayerDir = (Resolve-Path -LiteralPath $PlayerDir).ProviderPath
if (!(Test-Path -LiteralPath (Join-Path $PlayerDir 'mpv.exe') -PathType Leaf)) {
    throw 'PlayerDir must contain mpv.exe.'
}
$portable = Join-Path $PlayerDir 'portable_config'
if (Test-Path -LiteralPath $portable -PathType Container) { $ConfigDir = $portable }
else { $ConfigDir = Join-Path $env:APPDATA 'mpv' }
$settings = Join-Path $PlayerDir 'settings.xml'
if (Test-Path -LiteralPath $settings) {
    $s = ([xml](Get-Content -LiteralPath $settings -Raw)).settings
    if ($s.arch -ne 'x86_64' -or $s.channel -notin 'weekly','daily') {
        throw 'Check settings.xml first. Expected x86_64 and weekly or daily. Existing settings left intact.'
    }
}
$plan = @()
foreach ($name in 'windows/settings.xml','windows/update-mpv.ps1','windows/updater.bat','scripts/player-update.lua') {
    $source = Join-Path $PSScriptRoot $name
    $target = if ($name.StartsWith('windows/')) { Join-Path $PlayerDir (Split-Path -Leaf $name) }
              else { Join-Path $ConfigDir $name }
    if (!(Test-Path -LiteralPath $source -PathType Leaf)) { throw "Missing $source" }
    $exists = Test-Path -LiteralPath $target
    if ($exists -and $target -eq $settings) { continue }
    if ($exists) {
        if (!(Test-Path -LiteralPath $target -PathType Leaf) -or (Get-Item -LiteralPath $target -Force).LinkType) {
            throw "Expected a regular file at $target"
        }
        # In Windows PowerShell, Get-FileHash can return nothing during -WhatIf.
        if ([Collections.StructuralComparisons]::StructuralEqualityComparer.Equals(
            [IO.File]::ReadAllBytes($source), [IO.File]::ReadAllBytes($target))) { continue }
        if (!$Replace) { throw "Different file at $target. Review it, then use -Replace to back it up and install." }
    }
    $plan += [pscustomobject]@{Name=$name; Source=$source; Target=$target; Exists=$exists}
}
if (!$plan) { Write-Output 'Update on Exit already installed.'; return }
foreach ($entry in $plan) { Write-Output $entry.Target }
if (!$PSCmdlet.ShouldProcess($PlayerDir, "Install $($plan.Count) file(s) for mpv Update on Exit")) { return }
$backup = Join-Path $ConfigDir ('backups/mpv-update-on-exit-' + (Get-Date -Format 'yyyyMMdd-HHmmss-ffff'))
foreach ($entry in $plan) {
    if ($entry.Exists) {
        $copy = Join-Path $backup $entry.Name
        [void][IO.Directory]::CreateDirectory((Split-Path -Parent $copy))
        [IO.File]::Copy($entry.Target, $copy)
    }
}
if (Test-Path -LiteralPath $backup) { Write-Output "Original files: $backup" }
foreach ($entry in $plan) {
    [void][IO.Directory]::CreateDirectory((Split-Path -Parent $entry.Target))
    [IO.File]::Copy($entry.Source, $entry.Target, $entry.Exists)
}
Write-Output 'Installed. Restart mpv to load the hook.'
