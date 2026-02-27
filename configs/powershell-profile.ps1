# ═══════════════════════════════════════════════════════════════
#  PowerShell Profile Override
#  Loaded automatically after the main CTT profile.
#  Safe to edit — this file will NOT be auto-overwritten.
#
#  Installed to: ~/Documents/PowerShell/profile.ps1
# ═══════════════════════════════════════════════════════════════

# ─── THEME ────────────────────────────────────────────────────
# Overrides CTT's default cobalt2 theme with the custom prompt.
function Get-Theme_Override {
    $themePath = "$HOME\Documents\PowerShell\yazan.omp.json"
    if (Test-Path $themePath) {
        oh-my-posh init pwsh --config $themePath | Invoke-Expression
    } else {
        # Fallback to a remote Catppuccin theme
        $url = "https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/catppuccin_mocha.omp.json"
        try {
            Invoke-RestMethod -Uri $url -OutFile $themePath -ErrorAction Stop
            oh-my-posh init pwsh --config $themePath | Invoke-Expression
        } catch {
            oh-my-posh init pwsh --config "$url" | Invoke-Expression
        }
    }
}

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
