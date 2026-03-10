# ═══════════════════════════════════════════════════════════════
#  PowerShell Profile Override
#  Loaded automatically after the main CTT profile.
#  Safe to edit — this file will NOT be auto-overwritten.
#
#  Installed to: ~/Documents/PowerShell/profile.ps1
# ═══════════════════════════════════════════════════════════════

# ─── READLINE ─────────────────────────────────────────────────
# PSReadLine is pre-loaded in PS7 — only configure it, don't re-import
Set-PSReadLineOption -PredictionSource History    -ErrorAction SilentlyContinue
Set-PSReadLineOption -PredictionViewStyle ListView -ErrorAction SilentlyContinue
Set-PSReadLineKeyHandler -Key UpArrow   -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
Set-PSReadLineKeyHandler -Key Tab       -Function MenuComplete

# ─── LAZY MODULES (PS7 only) ──────────────────────────────────
if ($PSVersionTable.PSVersion.Major -ge 7) {

    # Terminal-Icons: lazy-load on first Get-ChildItem call (~saves 720ms at startup)
    Set-Item -Path function:global:Get-ChildItem -Value {
        Remove-Item -Path function:global:Get-ChildItem -ErrorAction SilentlyContinue
        Import-Module Terminal-Icons -ErrorAction SilentlyContinue
        Microsoft.PowerShell.Management\Get-ChildItem @args
    }

    # posh-git: lazy-load on first `git <Tab>` press (~saves 1760ms at startup)
    Register-ArgumentCompleter -Native -CommandName git -ScriptBlock {
        param($word, $ast, $cursor)
        if (-not (Get-Module posh-git)) {
            Import-Module posh-git -Global -ErrorAction SilentlyContinue
        }
        # Delegate to posh-git's native completer now that it's loaded
        $completer = (Get-Module posh-git).ExportedCommands['TabExpansion2']
        if ($completer) { & $completer $word $ast $cursor }
    }
}

# ─── ZOXIDE (cached) ──────────────────────────────────────────
# Cache the init script — regenerate only if zoxide is updated
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    $_zCache = "$env:TEMP\zoxide_init_$env:USERNAME.ps1"
    $_zExe   = (Get-Command zoxide).Source
    $_zTime  = (Get-Item $_zExe).LastWriteTimeUtc
    $_cTime  = if (Test-Path $_zCache) { (Get-Item $_zCache).LastWriteTimeUtc } else { [datetime]::MinValue }
    if ($_zTime -gt $_cTime) { zoxide init powershell | Set-Content $_zCache -Encoding UTF8 }
    . $_zCache
    Remove-Variable _zCache, _zExe, _zTime, _cTime
}

# ─── THEME (cached) ───────────────────────────────────────────
# Cache oh-my-posh init output — regenerate only when theme file changes (~saves 380ms)
$_themePath = Join-Path (Split-Path $PROFILE) "yazan.omp.json"
if (Test-Path $_themePath) {
    $_ompCache  = "$env:TEMP\omp_init_$env:USERNAME.ps1"
    $_themeTime = (Get-Item $_themePath).LastWriteTimeUtc
    $_cacheTime = if (Test-Path $_ompCache) { (Get-Item $_ompCache).LastWriteTimeUtc } else { [datetime]::MinValue }
    if ($_themeTime -gt $_cacheTime) {
        oh-my-posh init pwsh --config $_themePath | Set-Content $_ompCache -Encoding UTF8
    }
    . $_ompCache
    Remove-Variable _ompCache, _themeTime, _cacheTime
} else {
    $url = "https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/catppuccin_mocha.omp.json"
    try {
        Invoke-RestMethod -Uri $url -OutFile $_themePath -ErrorAction Stop
        oh-my-posh init pwsh --config $_themePath | Invoke-Expression
    } catch {
        oh-my-posh init pwsh --config $url | Invoke-Expression
    }
}
Remove-Variable _themePath

# ─── EXTRA FUNCTIONS ──────────────────────────────────────────

# Reload profile without restarting the shell
function reload {
    . $PROFILE
    Write-Host " Profile reloaded" -ForegroundColor Green
}

# Show PATH entries one per line, highlight missing ones
function path {
    $env:PATH -split ';' | Where-Object { $_ } | ForEach-Object {
        if (Test-Path $_) { Write-Host $_ -ForegroundColor Cyan }
        else              { Write-Host $_ -ForegroundColor DarkGray }
    }
}

# Weather (requires internet)
function weather {
    param([string]$city = "")
    try { (Invoke-WebRequest "https://wttr.in/$($city)?format=3" -UseBasicParsing).Content }
    catch { Write-Host "Could not fetch weather" -ForegroundColor Red }
}
function weather2 {
    param([string]$city = "")
    try { (Invoke-WebRequest "https://wttr.in/$city" -UseBasicParsing).Content }
    catch { Write-Host "Could not fetch weather" -ForegroundColor Red }
}

# Directory size
function dirsize {
    param([string]$path = ".")
    $bytes = (Get-ChildItem $path -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    $size = switch ($bytes) {
        { $_ -gt 1GB } { "{0:N2} GB" -f ($_ / 1GB) }
        { $_ -gt 1MB } { "{0:N2} MB" -f ($_ / 1MB) }
        { $_ -gt 1KB } { "{0:N2} KB" -f ($_ / 1KB) }
        default         { "$bytes B" }
    }
    Write-Host "  $size" -ForegroundColor Yellow
}

# Create project folder, navigate, init git
function proj {
    param([string]$name)
    mkcd $name
    git init
    Write-Host " Project '$name' initialized" -ForegroundColor Green
}

# Quick HTTP server
function serve {
    param([int]$port = 3000)
    Write-Host " Serving on http://localhost:$port  (Ctrl+C to stop)" -ForegroundColor Cyan
    if (Test-CommandExists npx) { npx http-server -p $port }
    elseif (Test-CommandExists python) { python -m http.server $port }
    else { Write-Host "No http server found (install Node or Python)" -ForegroundColor Red }
}

# Pretty-print JSON
function jpp {
    param([Parameter(ValueFromPipeline)]$input)
    $input | ConvertFrom-Json | ConvertTo-Json -Depth 50
}

# Open current dir
function c.        { code . }
function e.        { explorer . }
function admin-here { Start-Process wt -Verb RunAs -ArgumentList "pwsh -NoExit -Command Set-Location '$((Get-Location).Path)'" }

# Git extras
function gd      { git diff }
function gds     { git diff --staged }
function glog    { git log --oneline --graph --color --decorate -20 }
function gundo   { git reset --soft HEAD~1 }
function gbranch { git branch -a }
function gswitch { param([string]$b) git switch $b }
function gnew    { param([string]$b) git switch -c $b }
function gstash  { git stash }
function gpop    { git stash pop }
function gclean  { git clean -fd }

# Show environment variables with optional filter
function envs {
    param([string]$filter = "")
    Get-ChildItem Env: | Where-Object { $_.Name -match $filter } |
        Sort-Object Name | Format-Table Name, Value -AutoSize
}

# Show listening ports
function ports {
    netstat -ano | Select-String "LISTENING" | ForEach-Object {
        $parts = ($_ -replace '\s+', ' ').Trim().Split(' ')
        [PSCustomObject]@{ Protocol = $parts[0]; LocalAddr = $parts[1]; State = $parts[3]; PID = $parts[4] }
    } | Format-Table -AutoSize
}

# Top processes by CPU or memory
function top {
    param([string]$by = "cpu", [int]$n = 15)
    if ($by -eq "mem") {
        Get-Process | Sort-Object WorkingSet -Descending | Select-Object -First $n |
            Format-Table Name, Id, @{L="Mem(MB)";E={[math]::Round($_.WorkingSet/1MB,1)}} -AutoSize
    } else {
        Get-Process | Sort-Object CPU -Descending | Select-Object -First $n |
            Format-Table Name, Id, @{L="CPU(s)";E={[math]::Round($_.CPU,1)}} -AutoSize
    }
}

# Base64
function b64enc { param([string]$s) [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($s)) }
function b64dec { param([string]$s) [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($s)) }

# Generate random password and copy to clipboard
function genpass {
    param([int]$length = 20)
    $chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*'
    $pass  = -join (1..$length | ForEach-Object { $chars[(Get-Random -Maximum $chars.Length)] })
    $pass | Set-Clipboard
    Write-Host " $pass  (copied)" -ForegroundColor Green
}

# ─── STARTUP GREETING ─────────────────────────────────────────
if ($Host.Name -eq 'ConsoleHost') {
    $hour   = (Get-Date).Hour
    $greet  = switch ($hour) {
        { $_ -lt  6 } { "Night owl mode" }
        { $_ -lt 12 } { "Good morning"   }
        { $_ -lt 17 } { "Good afternoon" }
        { $_ -lt 21 } { "Good evening"   }
        default        { "Late night grind" }
    }
    Write-Host "  $greet, $env:USERNAME" -ForegroundColor Magenta
}
