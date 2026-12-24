[CmdletBinding()]
param(
    [ValidateSet("herdr", "nvim", "lazygit", "btop", "vim", "emacs")]
    [string[]]$Package = @("herdr")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$repo = $PSScriptRoot
$homeDir = $env:USERPROFILE
$appData = $env:APPDATA

foreach ($name in $Package) {
    $source = switch ($name) {
        "herdr" { Join-Path $repo "herdr\herdr" }
        "nvim" { Join-Path $repo "nvim\.config\nvim" }
        "lazygit" { Join-Path $repo "lazygit\.config\lazygit" }
        "btop" { Join-Path $repo "btop\.config\btop" }
        "vim" { Join-Path $repo "vim" }
        "emacs" { Join-Path $repo "emacs" }
    }

    $target = switch ($name) {
        "herdr" { Join-Path $appData "herdr" }
        "nvim" { Join-Path $homeDir ".config\nvim" }
        "lazygit" { Join-Path $homeDir ".config\lazygit" }
        "btop" { Join-Path $homeDir ".config\btop" }
        "vim" { Join-Path $homeDir ".vim" }
        "emacs" { Join-Path $homeDir ".emacs.d" }
    }

    if (-not (Test-Path $source)) { throw "Package source not found: $source" }

    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null

    if (Test-Path $target) {
        $item = Get-Item $target -Force
        if ($item.LinkType) {
            Remove-Item $target -Force
        } else {
            $backup = "$target.backup-$([DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss'))"
            Move-Item $target $backup
            Write-Host "Backed up $target to $backup"
        }
    }

    try {
        New-Item -ItemType SymbolicLink -Path $target -Target $source -ErrorAction Stop | Out-Null
        Write-Host "Stowed $name -> $target (symbolic link)"
    } catch {
        New-Item -ItemType Junction -Path $target -Target $source | Out-Null
        Write-Host "Stowed $name -> $target (directory junction)"
    }
}
