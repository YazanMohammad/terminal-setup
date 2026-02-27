<#
.SYNOPSIS
    Sets up the terminal environment on a new Windows machine.
.DESCRIPTION
    Installs prerequisites (PowerShell 7, Windows Terminal, Oh My Posh,
    Nerd Fonts, PSReadLine, Terminal-Icons, zoxide) then copies all
    config files to the correct locations and registers CMD AutoRun.
.PARAMETER SkipFonts
    Skip the Nerd Font installation step.
.PARAMETER Force
    Overwrite existing config files even if they already exist.
.EXAMPLE
    .\setup.ps1
.EXAMPLE
    .\setup.ps1 -Force -SkipFonts
#>
[CmdletBinding()]
param(
    [switch]$SkipFonts,
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Continue'

$ScriptDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$ConfigDir  = Join-Path $ScriptDir "configs"
$ErrCount   = 0

function Write-Step { param($t) Write-Host "`n  $t" -ForegroundColor Cyan }
function Write-Ok   { param($t) Write-Host "    $t" -ForegroundColor Green }
function Write-Skip { param($t) Write-Host "    ~ $t" -ForegroundColor DarkGray }
function Write-Warn { param($t) Write-Host "    ! $t" -ForegroundColor Yellow }
function Write-Fail { param($t) Write-Host "    x $t" -ForegroundColor Red; $script:ErrCount++ }
function Test-Cmd   { param($n) $null -ne (Get-Command $n -ErrorAction SilentlyContinue) }

function Install-Via-Winget {
    param([string]$Id, [string]$Cmd, [string]$Name)
    if (Test-Cmd $Cmd) { Write-Skip "$Name already installed"; return }
    Write-Host "    Installing $Name ..." -NoNewline -ForegroundColor White
    winget install -e --id $Id --accept-source-agreements --accept-package-agreements --silent 2>$null
    if ($LASTEXITCODE -eq 0) { Write-Host " done" -ForegroundColor Green }
    else { Write-Host " FAILED" -ForegroundColor Red; $script:ErrCount++ }
}

# ── Header ─────────────────────────────────────────────────────────
Write-Host ""
Write-Host "  Terminal Setup for Windows" -ForegroundColor Magenta
Write-Host "  ─────────────────────────────────────────" -ForegroundColor DarkGray
Write-Host ""

# ── 0. winget check ────────────────────────────────────────────────
Write-Step "Checking winget..."
if (-not (Test-Cmd winget)) {
    Write-Fail "winget not found. Install 'App Installer' from the Microsoft Store, then re-run."
    exit 1
}
Write-Ok "winget available"

# ── 1. Core tools ──────────────────────────────────────────────────
Write-Step "Installing core tools..."
Install-Via-Winget "Microsoft.PowerShell"       "pwsh"        "PowerShell 7"
Install-Via-Winget "Microsoft.WindowsTerminal"  "wt"          "Windows Terminal"
Install-Via-Winget "JanDeDobbeleer.OhMyPosh"    "oh-my-posh"  "Oh My Posh"
Install-Via-Winget "ajeetdsouza.zoxide"         "zoxide"      "zoxide"
if (-not (Test-Cmd git)) {
    Install-Via-Winget "Git.Git" "git" "Git"
}

# Refresh PATH so newly installed tools are found
$env:PATH = [System.Environment]::GetEnvironmentVariable("PATH", "Machine") + ";" +
            [System.Environment]::GetEnvironmentVariable("PATH", "User")

# ── 2. PowerShell modules ──────────────────────────────────────────
Write-Step "Installing PowerShell modules..."
foreach ($mod in @("PSReadLine", "Terminal-Icons")) {
    if (Get-Module -ListAvailable -Name $mod) {
        Write-Skip "$mod already installed"
    } else {
        Write-Host "    Installing $mod ..." -NoNewline -ForegroundColor White
        Install-Module -Name $mod -Scope CurrentUser -Force -SkipPublisherCheck -ErrorAction SilentlyContinue
        Write-Host " done" -ForegroundColor Green
    }
}

# ── 3. Nerd Font ───────────────────────────────────────────────────
if (-not $SkipFonts) {
    Write-Step "Installing CaskaydiaCove Nerd Font..."
    [System.Reflection.Assembly]::LoadWithPartialName('System.Drawing') | Out-Null
    $installed = (New-Object System.Drawing.Text.InstalledFontCollection).Families.Name
    if ($installed -match 'CaskaydiaCove') {
        Write-Skip "CaskaydiaCove NF already installed"
    } elseif (Test-Cmd oh-my-posh) {
        oh-my-posh font install CascadiaCode 2>$null
        Write-Ok "CaskaydiaCove NF installed"
    } else {
        Write-Warn "oh-my-posh not in PATH yet — install CaskaydiaCove NF manually or re-run."
    }
}

# ── 4. Copy configs ────────────────────────────────────────────────
Write-Step "Copying configuration files..."

$PsDir = Split-Path $PROFILE

function Copy-Config {
    param([string]$Src, [string]$Dst, [string]$Label)
    $srcFull = Join-Path $ConfigDir $Src
    if (-not (Test-Path $srcFull)) { Write-Fail "Source not found: $srcFull"; return }
    $dstDir  = Split-Path $Dst
    if ($dstDir -and -not (Test-Path $dstDir)) { New-Item -ItemType Directory -Path $dstDir -Force | Out-Null }
    if ((Test-Path $Dst) -and -not $Force) {
        Write-Skip "$Label already exists  (use -Force to overwrite)"
    } else {
        Copy-Item $srcFull $Dst -Force
        Write-Ok "$Label  ->  $Dst"
    }
}

# Oh My Posh theme
Copy-Config "yazan.omp.json"        (Join-Path $PsDir "yazan.omp.json")        "OMP theme"

# PowerShell override profile
Copy-Config "powershell-profile.ps1" (Join-Path $PsDir "profile.ps1")           "PS profile override"

# CMD aliases
$CmdProfile = "$HOME\Documents\cmd_profile.bat"
Copy-Config "cmd_profile.bat"        $CmdProfile                                 "CMD profile"

# Windows Terminal — only copy if WT is freshly installed (no settings.json yet),
# otherwise inject only the color scheme to avoid overwriting existing profiles.
$WtSettingsDir  = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState"
$WtSettingsFile = "$WtSettingsDir\settings.json"
$WtConfigSrc    = Join-Path $ConfigDir "windows-terminal.json"

if (-not (Test-Path $WtSettingsDir)) {
    Write-Skip "Windows Terminal not installed, skipping WT config"
} elseif (-not (Test-Path $WtSettingsFile) -or $Force) {
    Copy-Item $WtConfigSrc $WtSettingsFile -Force
    Write-Ok "Windows Terminal settings  ->  $WtSettingsFile"
} else {
    # Inject Catppuccin Mocha scheme if missing
    try {
        $settings = Get-Content $WtSettingsFile -Raw | ConvertFrom-Json
        $hasScheme = ($settings.schemes | Where-Object { $_.name -eq "Catppuccin Mocha" }).Count -gt 0
        if (-not $hasScheme) {
            $srcSettings = Get-Content $WtConfigSrc -Raw | ConvertFrom-Json
            $scheme = $srcSettings.schemes | Where-Object { $_.name -eq "Catppuccin Mocha" }
            if (-not $settings.schemes) { $settings | Add-Member -MemberType NoteProperty -Name schemes -Value @() }
            $settings.schemes += $scheme
            $settings | ConvertTo-Json -Depth 20 | Set-Content $WtSettingsFile
            Write-Ok "Injected Catppuccin Mocha into Windows Terminal"
        } else {
            Write-Skip "Catppuccin Mocha already in WT settings"
        }
    } catch {
        Write-Warn "Could not update WT settings: $_"
    }
}

# ── 5. CMD AutoRun registry ────────────────────────────────────────
Write-Step "Registering CMD AutoRun..."
$RegPath = "HKCU:\Software\Microsoft\Command Processor"
if (-not (Test-Path $RegPath)) { New-Item -Path $RegPath -Force | Out-Null }
Set-ItemProperty -Path $RegPath -Name "AutoRun" -Value $CmdProfile -Type String -Force
Write-Ok "CMD AutoRun  ->  $CmdProfile"

# ── 6. Done ────────────────────────────────────────────────────────
Write-Host ""
Write-Host "  ─────────────────────────────────────────" -ForegroundColor DarkGray
if ($ErrCount -eq 0) {
    Write-Host "  All done! Restart Windows Terminal to see everything." -ForegroundColor Green
} else {
    Write-Host "  Done with $ErrCount warning(s) — check output above." -ForegroundColor Yellow
}
Write-Host ""
