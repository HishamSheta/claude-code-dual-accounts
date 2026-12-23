<#
.SYNOPSIS
    Removes everything setup.ps1 created. Your shared memory and chat history are kept.

.DESCRIPTION
    1. Unlinks the shared junctions in ~/.claude-<name> (link only; the data in ~/.claude stays).
    2. Deletes ~/.claude-<name> (the second account's login and its own settings).
    3. Deletes the %APPDATA%\Code-<Name> VS Code instance data.
    4. Deletes the desktop shortcut and the right-click menu entry.

    Close the "VS Code - <Name>" window before running this.

    Do NOT delete ~/.claude-<name> with "Remove-Item -Recurse" in Windows PowerShell 5.1:
    it follows junctions and can delete the shared data in ~/.claude. This script unlinks first.

.EXAMPLE
    .\uninstall.ps1

.EXAMPLE
    .\uninstall.ps1 -Name Client -Confirm:$false
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [ValidatePattern('^[A-Za-z0-9]+$')]
    [string]$Name = 'Work',

    [switch]$NoShortcut,
    [switch]$NoContextMenu,

    # Overridable for testing.
    [string]$UserHome = $env:USERPROFILE,
    [string]$AppData = $env:APPDATA
)

$ErrorActionPreference = 'Stop'

$altDir = Join-Path $UserHome (".claude-" + $Name.ToLowerInvariant())
$vsData = Join-Path $AppData "Code-$Name"

function Write-Ok([string]$Text)   { Write-Host "    [ok]   $Text" -ForegroundColor Green }
function Write-Skip([string]$Text) { Write-Host "    [skip] $Text" -ForegroundColor DarkGray }

if (-not $PSCmdlet.ShouldProcess("'$Name' account setup ($altDir, $vsData, shortcut, menu)", 'Remove')) { return }

# 1 + 2. Unlink junctions first, then delete what is left.
if (Test-Path $altDir) {
    Get-ChildItem $altDir -Force | Where-Object { $_.LinkType -eq 'Junction' } | ForEach-Object {
        [System.IO.Directory]::Delete($_.FullName)   # removes the link, not the target
        Write-Ok "unlinked $($_.Name) (shared data kept)"
    }
    $leftover = @(Get-ChildItem $altDir -Recurse -Force -Attributes ReparsePoint -ErrorAction SilentlyContinue)
    if ($leftover.Count -gt 0) { throw "Links still present in $altDir. Stopped to protect your data." }
    Remove-Item $altDir -Recurse -Force
    Write-Ok "deleted $altDir"
} else { Write-Skip "$altDir not found" }

# 3. VS Code instance data
if (Test-Path $vsData) {
    Remove-Item $vsData -Recurse -Force
    Write-Ok "deleted $vsData"
} else { Write-Skip "$vsData not found" }

# 4. Shortcut and menu
if (-not $NoShortcut) {
    $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) "VS Code - $Name.lnk"
    if (Test-Path $lnk) { Remove-Item $lnk -Force; Write-Ok "deleted $lnk" } else { Write-Skip 'shortcut not found' }
}
if (-not $NoContextMenu) {
    foreach ($key in "HKCU:\Software\Classes\Directory\shell\VSCode$Name",
                     "HKCU:\Software\Classes\Directory\Background\shell\VSCode$Name") {
        if (Test-Path $key) { Remove-Item $key -Recurse -Force; Write-Ok "removed menu entry $key" }
    }
}

Write-Host "`nDone. Your memory and chat history in ~/.claude are untouched." -ForegroundColor Green
