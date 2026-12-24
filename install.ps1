# Install the user-level Claude Code files from this repo, or copy repo templates.
# Windows PowerShell. Safe to run more than once.

[CmdletBinding()]
param(
    [switch]$Copy,
    [string]$ConfigDir = "",
    [Parameter(Position = 0)]
    [string]$Command = "install",
    [Parameter(Position = 1)]
    [string]$Target = ""
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$script:BackedUp = $false

if (-not $ConfigDir) {
    if ($env:CLAUDE_CONFIG_DIR) {
        $ConfigDir = $env:CLAUDE_CONFIG_DIR
    } else {
        $ConfigDir = Join-Path $HOME ".claude"
    }
}

function Show-Usage {
    @"
Usage:
  .\install.ps1 [-Copy] [-ConfigDir DIR]
  .\install.ps1 bootstrap TARGET_REPO [-ConfigDir DIR]

Install backs up existing files, then symlinks (default) or copies the global files into the Claude config directory.
If Windows refuses a symlink, the installer copies that path instead.
bootstrap copies templates\repo into TARGET_REPO and leaves existing files alone.
"@
}

if ($Command -eq "-h" -or $Command -eq "--help" -or $Command -eq "help") {
    Show-Usage
    exit 0
}

function Get-BackupRoot {
    $backups = Join-Path $ConfigDir "backups"
    New-Item -ItemType Directory -Force -Path $backups | Out-Null
    do {
        $name = "universalclaude-" + [guid]::NewGuid().ToString("N")
        $path = Join-Path $backups $name
    } while (Test-Path -LiteralPath $path)
    New-Item -ItemType Directory -Path $path | Out-Null
    return $path
}

function Test-SameLink([string]$Dest, [string]$Src) {
    if (-not (Test-Path -LiteralPath $Dest)) { return $false }
    $item = Get-Item -LiteralPath $Dest -Force
    if (-not $item.LinkType) { return $false }
    $current = $item.Target
    if ($current -is [array]) { $current = $current[0] }
    return ($current -eq $Src)
}

function Test-SameCopy([string]$Src, [string]$Dest) {
    if (-not (Test-Path -LiteralPath $Dest)) { return $false }
    $destItem = Get-Item -LiteralPath $Dest -Force
    if ($destItem.LinkType) { return $false }
    if (Test-Path -LiteralPath $Src -PathType Container) {
        if (-not (Test-Path -LiteralPath $Dest -PathType Container)) { return $false }
        $srcFiles = Get-ChildItem -LiteralPath $Src -Recurse -File | ForEach-Object { $_.FullName.Substring($Src.Length) }
        $destFiles = Get-ChildItem -LiteralPath $Dest -Recurse -File | ForEach-Object { $_.FullName.Substring($Dest.Length) }
        if (@($srcFiles).Count -ne @($destFiles).Count) { return $false }
        foreach ($rel in $srcFiles) {
            $left = Join-Path $Src $rel
            $right = Join-Path $Dest $rel
            if (-not (Test-Path -LiteralPath $right)) { return $false }
            if ((Get-FileHash -LiteralPath $left).Hash -ne (Get-FileHash -LiteralPath $right).Hash) { return $false }
        }
        return $true
    }
    if (-not (Test-Path -LiteralPath $Dest -PathType Leaf)) { return $false }
    return ((Get-FileHash -LiteralPath $Src).Hash -eq (Get-FileHash -LiteralPath $Dest).Hash)
}

function Install-Path([string]$Src, [string]$Dest, [string]$BackupDir) {
    $useCopy = [bool]$Copy

    if (-not $useCopy -and (Test-SameLink $Dest $Src)) {
        Write-Output "unchanged  $Dest"
        return
    }
    if (Test-SameCopy $Src $Dest) {
        Write-Output "unchanged  $Dest"
        return
    }

    if (Test-Path -LiteralPath $Dest) {
        $rel = $Dest.Substring($ConfigDir.Length).TrimStart("\", "/")
        $backupDest = Join-Path $BackupDir $rel
        $backupParent = Split-Path -Parent $backupDest
        New-Item -ItemType Directory -Force -Path $backupParent | Out-Null
        Copy-Item -LiteralPath $Dest -Destination $backupDest -Recurse -Force
        Remove-Item -LiteralPath $Dest -Recurse -Force
        $script:BackedUp = $true
        Write-Output "backed up  $Dest"
    }

    $parent = Split-Path -Parent $Dest
    New-Item -ItemType Directory -Force -Path $parent | Out-Null

    if (-not $useCopy) {
        try {
            New-Item -ItemType SymbolicLink -Path $Dest -Target $Src | Out-Null
            Write-Output "linked     $Dest"
            return
        } catch {
            Write-Output "symlink unavailable, copying $Dest"
        }
    }

    Copy-Item -LiteralPath $Src -Destination $Dest -Recurse -Force
    Write-Output "copied     $Dest"
}

function Install-Global {
    $backup = Get-BackupRoot
    New-Item -ItemType Directory -Force -Path (Join-Path $ConfigDir "skills") | Out-Null

    Install-Path (Join-Path $Root "global\CLAUDE.md") (Join-Path $ConfigDir "CLAUDE.md") $backup
    Install-Path (Join-Path $Root "global\settings.json") (Join-Path $ConfigDir "settings.json") $backup

    Get-ChildItem -LiteralPath (Join-Path $Root "global\skills") -Directory | ForEach-Object {
        $dest = Join-Path $ConfigDir ("skills\" + $_.Name)
        Install-Path $_.FullName $dest $backup
    }

    if ($script:BackedUp) {
        Write-Output "Backups are in $backup"
    }
    Write-Output "User config directory: $ConfigDir"
    Write-Output "Sign in locally with: claude, then /login using the Claude subscription. No API key is required."
    Write-Output "For CI, run claude setup-token and save it with: gh secret set CLAUDE_CODE_OAUTH_TOKEN -R HarleyCoops/universalclaude"
    Write-Output "MCP servers are not written to ~/.claude.json. See mcp/README.md."
}

function Copy-Missing([string]$Src, [string]$Dest) {
    if (Test-Path -LiteralPath $Dest) {
        Write-Output "kept       $Dest"
        return
    }
    $parent = Split-Path -Parent $Dest
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
    Copy-Item -LiteralPath $Src -Destination $Dest -Force
    Write-Output "added      $Dest"
}

function Install-Bootstrap([string]$Repo) {
    if (-not $Repo) {
        throw "bootstrap needs a target repo path"
    }
    if (-not (Test-Path -LiteralPath $Repo -PathType Container)) {
        throw "Target repo does not exist: $Repo"
    }

    $templateRoot = Join-Path $Root "templates\repo"
    Get-ChildItem -LiteralPath $templateRoot -Recurse -File -Force | ForEach-Object {
        $rel = $_.FullName.Substring($templateRoot.Length).TrimStart("\", "/")
        $dest = Join-Path $Repo $rel
        Copy-Missing $_.FullName $dest
    }
}

if ($Command -eq "bootstrap") {
    Install-Bootstrap $Target
} elseif ($Command -eq "install") {
    Install-Global
} else {
    Show-Usage
    exit 1
}
