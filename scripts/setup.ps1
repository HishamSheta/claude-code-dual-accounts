<#
.SYNOPSIS
    Adds a second Claude Code account to VS Code that shares memory with your main account.

.DESCRIPTION
    Creates four things. Nothing in ~/.claude or your normal VS Code is modified.

      1. ~/.claude-<name>       A second Claude Code config folder with its own login.
                                Memory, chat history, checkpoints, plans, skills, plugins,
                                agents and commands are junctions to ~/.claude, so both
                                accounts read and write the same data.
      2. %APPDATA%\Code-<Name>  A separate VS Code instance whose Claude extension uses
                                that folder, with a colored title bar and a [NAME] prefix.
      3. A "VS Code - <Name>" shortcut on the desktop.
      4. An "Open with Code - <Name>" entry in the folder right-click menu (current user).

    Safe to run more than once: existing items are kept and reported as [skip].

.PARAMETER Name
    Label for the second account. Letters and digits only. Default: Work.

.PARAMETER Color
    Title bar and status bar color of the second VS Code instance. Default: #8B1E1E.

.PARAMETER CodeExe
    Path to Code.exe. Default: the per-user VS Code install location.

.PARAMETER NoShortcut
    Do not create the desktop shortcut.

.PARAMETER NoContextMenu
    Do not add the folder right-click menu entry.

.EXAMPLE
    .\setup.ps1

.EXAMPLE
    .\setup.ps1 -Name Client -Color '#1E5A8B'
#>
[CmdletBinding()]
param(
    [ValidatePattern('^[A-Za-z0-9]+$')]
    [string]$Name = 'Work',

    [ValidatePattern('^#[0-9A-Fa-f]{6}$')]
    [string]$Color = '#8B1E1E',

    [string]$CodeExe = (Join-Path $env:LOCALAPPDATA 'Programs\Microsoft VS Code\Code.exe'),

    [switch]$NoShortcut,
    [switch]$NoContextMenu,

    # Overridable for testing.
    [string]$UserHome = $env:USERPROFILE,
    [string]$AppData = $env:APPDATA
)

$ErrorActionPreference = 'Stop'

$slug          = $Name.ToLowerInvariant()
$mainDir       = Join-Path $UserHome '.claude'
$altDir        = Join-Path $UserHome ".claude-$slug"
$vsMainUser    = Join-Path $AppData 'Code\User'
$vsData        = Join-Path $AppData "Code-$Name"
$vsUser        = Join-Path $vsData 'User'
$sharedFolders = @('projects', 'file-history', 'plans', 'tasks', 'skills', 'plugins', 'agents', 'commands')
$utf8NoBom     = New-Object System.Text.UTF8Encoding $false

function Write-Step([string]$Text) { Write-Host "`n==> $Text" -ForegroundColor Cyan }
function Write-Ok([string]$Text)   { Write-Host "    [ok]   $Text" -ForegroundColor Green }
function Write-Skip([string]$Text) { Write-Host "    [skip] $Text" -ForegroundColor DarkGray }

if (-not (Test-Path $mainDir)) {
    throw "Claude Code config folder not found: $mainDir. Open Claude Code in VS Code, sign in once, then run this again."
}
if (-not ($NoShortcut -and $NoContextMenu) -and -not (Test-Path $CodeExe)) {
    throw "VS Code not found at $CodeExe. Pass the correct path with -CodeExe."
}

# ---------------------------------------------------------------------------
# 1. Second Claude config folder, sharing memory with the main one
# ---------------------------------------------------------------------------
Write-Step "Claude config for the '$Name' account: $altDir"

if (-not (Test-Path $altDir)) {
    New-Item -ItemType Directory -Path $altDir | Out-Null
    Write-Ok 'created folder'
}

foreach ($folder in $sharedFolders) {
    $target = Join-Path $mainDir $folder
    $link   = Join-Path $altDir $folder
    if (-not (Test-Path $target)) { New-Item -ItemType Directory -Path $target | Out-Null }

    if (Test-Path $link) {
        if ((Get-Item $link -Force).LinkType -eq 'Junction') { Write-Skip "$folder already shared" }
        else { Write-Warning "$link is a real folder, not a link. Left as is, so it is NOT shared." }
        continue
    }
    New-Item -ItemType Junction -Path $link -Target $target | Out-Null
    Write-Ok "$folder -> shared with ~/.claude"
}

$altSettings = Join-Path $altDir 'settings.json'
$mainSettings = Join-Path $mainDir 'settings.json'
if ((Test-Path $mainSettings) -and -not (Test-Path $altSettings)) {
    Copy-Item $mainSettings $altSettings
    Write-Ok 'settings.json copied (permissions, plugins, model)'
} else { Write-Skip 'settings.json' }

$altClaudeMd = Join-Path $altDir 'CLAUDE.md'
if (-not (Test-Path $altClaudeMd)) {
    [System.IO.File]::WriteAllText($altClaudeMd, "@~/.claude/CLAUDE.md`n", $utf8NoBom)
    Write-Ok 'CLAUDE.md imports your main ~/.claude/CLAUDE.md (always in sync)'
} else { Write-Skip 'CLAUDE.md' }

# User-level MCP servers live in ~/.claude.json; copy just that section.
$mainState = Join-Path $UserHome '.claude.json'
$altState  = Join-Path $altDir '.claude.json'
if ((Test-Path $mainState) -and -not (Test-Path $altState)) {
    $mcpJson = $null
    if (Get-Command node -ErrorAction SilentlyContinue) {
        $js = "const j=JSON.parse(require('fs').readFileSync(process.argv[1],'utf8'));" +
              "const m=j.mcpServers||{};if(Object.keys(m).length)process.stdout.write(JSON.stringify({mcpServers:m},null,2))"
        $mcpJson = (& node -e $js $mainState) -join "`n"
    } else {
        try {
            $state = Get-Content $mainState -Raw | ConvertFrom-Json
            if ($state.mcpServers -and @($state.mcpServers.PSObject.Properties).Count -gt 0) {
                $mcpJson = @{ mcpServers = $state.mcpServers } | ConvertTo-Json -Depth 20
            }
        } catch {
            Write-Warning "Could not read MCP servers from $mainState. Add them again in the $Name instance if you need them."
        }
    }
    if ($mcpJson) {
        [System.IO.File]::WriteAllText($altState, $mcpJson, $utf8NoBom)
        Write-Ok 'MCP servers copied'
    } else { Write-Skip 'no user-level MCP servers to copy' }
} else { Write-Skip 'MCP servers' }

# ---------------------------------------------------------------------------
# 2. Separate VS Code instance that points Claude at the second folder
# ---------------------------------------------------------------------------
Write-Step "VS Code instance for '$Name': $vsData"
New-Item -ItemType Directory -Force -Path $vsUser | Out-Null

foreach ($item in 'keybindings.json', 'snippets') {
    $src = Join-Path $vsMainUser $item
    $dst = Join-Path $vsUser $item
    if ((Test-Path $src) -and -not (Test-Path $dst)) {
        Copy-Item $src $dst -Recurse
        Write-Ok "$item copied from your main VS Code"
    }
}

$vsSettings = Join-Path $vsUser 'settings.json'
$label      = $Name.ToUpperInvariant()
$altDirJson = $altDir.Replace('\', '\\')
$block = @"
    "claudeCode.environmentVariables": [
        { "name": "CLAUDE_CONFIG_DIR", "value": "$altDirJson" }
    ],
    "window.title": "[$label] `${activeEditorShort}`${separator}`${rootName}",
    "window.titleBarStyle": "custom",
    "workbench.colorCustomizations": {
        "titleBar.activeBackground": "$Color",
        "titleBar.activeForeground": "#FFFFFF",
        "titleBar.inactiveBackground": "$Color",
        "titleBar.inactiveForeground": "#DDDDDD",
        "statusBar.background": "$Color",
        "statusBar.foreground": "#FFFFFF"
    }
"@

if (Test-Path $vsSettings) {
    if ((Get-Content $vsSettings -Raw) -match 'CLAUDE_CONFIG_DIR') { Write-Skip 'settings.json already configured' }
    else { Write-Warning "$vsSettings exists. Add this block to it by hand:`n$block" }
} else {
    # Start from your main VS Code settings; our keys go last so they win.
    $inner = ''
    $mainVsSettings = Join-Path $vsMainUser 'settings.json'
    if (Test-Path $mainVsSettings) {
        $text  = (Get-Content $mainVsSettings -Raw).Trim()
        $open  = $text.IndexOf('{')
        $close = $text.LastIndexOf('}')
        if ($open -ge 0 -and $close -gt $open) {
            $inner = $text.Substring($open + 1, $close - $open - 1).Trim().TrimEnd(',')
        }
    }
    if ($inner) { $content = "{`n    $inner,`n$block`n}`n" } else { $content = "{`n$block`n}`n" }
    [System.IO.File]::WriteAllText($vsSettings, $content, $utf8NoBom)
    Write-Ok 'settings.json written (your settings + Claude account + colors)'
}

# ---------------------------------------------------------------------------
# 3. Desktop shortcut
# ---------------------------------------------------------------------------
if (-not $NoShortcut) {
    Write-Step 'Desktop shortcut'
    $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) "VS Code - $Name.lnk"
    $shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
    $shortcut.TargetPath       = $CodeExe
    $shortcut.Arguments        = "--user-data-dir `"$vsData`""
    $shortcut.IconLocation     = "$CodeExe,0"
    $shortcut.WorkingDirectory = $UserHome
    $shortcut.Description      = "VS Code with the $Name Claude account"
    $shortcut.Save()
    Write-Ok $lnk
}

# ---------------------------------------------------------------------------
# 4. Folder right-click menu (HKCU only, no admin needed)
# ---------------------------------------------------------------------------
if (-not $NoContextMenu) {
    Write-Step 'Folder right-click menu (current user only)'
    $menus = [ordered]@{
        "HKCU:\Software\Classes\Directory\shell\VSCode$Name"            = '%1'  # right-click a folder
        "HKCU:\Software\Classes\Directory\Background\shell\VSCode$Name" = '%V'  # right-click inside a folder
    }
    foreach ($key in $menus.Keys) {
        New-Item -Path $key -Force | Out-Null
        Set-ItemProperty -Path $key -Name '(default)' -Value "Open with Code - $Name"
        Set-ItemProperty -Path $key -Name 'Icon' -Value "`"$CodeExe`",0"
        New-Item -Path "$key\command" -Force | Out-Null
        Set-ItemProperty -Path "$key\command" -Name '(default)' -Value "`"$CodeExe`" --user-data-dir `"$vsData`" `"$($menus[$key])`""
    }
    Write-Ok "'Open with Code - $Name' added"
}

Write-Host "`nDone." -ForegroundColor Green
Write-Host "Next: open 'VS Code - $Name', open the Claude panel and sign in with your $Name account."
Write-Host "Your normal VS Code keeps your current account."
