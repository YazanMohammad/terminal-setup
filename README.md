# Terminal Setup

A beautiful, productive terminal environment for Windows (PowerShell + CMD) and WSL/Linux.

## Prompt Preview

```
╭─  ~/projects/my-app  on  main ●2 +1          ⬡ 20.11  ⊙ 15:30
╰─ ❯
```

- Path shortened with `~/` home prefix
- Git branch, dirty files `●`, staged `+`, ahead `↑`, behind `↓`
- Node / Python / .NET version shown only when inside those projects
- Time on the right
- `❯` turns red on non-zero exit code
- Previous prompts collapse to `❯` (transient prompt)

---

## What's Included

| Component | What it does |
|-----------|-------------|
| **Windows Terminal** | Catppuccin Mocha theme, CaskaydiaCove NF font, acrylic background, pane shortcuts |
| **Oh My Posh** | Custom two-line prompt (`yazan.omp.json`) |
| **PowerShell profile** | 40+ extra functions on top of CTT's base profile |
| **CMD profile** | DOSKEY aliases so CMD feels like a real shell |
| **WSL / Zsh** | Oh My Zsh + Powerlevel10k + autosuggestions + syntax highlighting + zoxide |

---

## Quick Start

### Windows (PowerShell 5+ or 7)

```powershell
git clone https://github.com/<your-username>/terminal-setup
cd terminal-setup
.\setup.ps1
```

> Restart Windows Terminal after setup completes.

**Options:**

```powershell
.\setup.ps1 -SkipFonts   # Skip Nerd Font installation
.\setup.ps1 -Force        # Overwrite existing config files
```

### WSL / Linux

```bash
git clone https://github.com/YazanMohammad/terminal-setup.git
cd terminal-setup
bash setup.sh
```

> Run `p10k configure` after setup to choose your Powerlevel10k style.

---

## What Gets Installed

### Windows (`setup.ps1`)

- [PowerShell 7](https://github.com/PowerShell/PowerShell) via winget
- [Windows Terminal](https://github.com/microsoft/terminal) via winget
- [Oh My Posh](https://ohmyposh.dev) via winget
- [zoxide](https://github.com/ajeetdsouza/zoxide) — smart `cd` with frecency
- [CaskaydiaCove Nerd Font](https://www.nerdfonts.com) via `oh-my-posh font install`
- PSReadLine, Terminal-Icons via Install-Module

### WSL / Linux (`setup.sh`)

- zsh
- [Oh My Zsh](https://ohmyzsh.sh)
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k)
- zsh-autosuggestions, zsh-syntax-highlighting, zsh-completions
- [zoxide](https://github.com/ajeetdsouza/zoxide)
- fzf, eza, bat

---

## File Structure

```
terminal-setup/
├── setup.ps1                   Windows setup script
├── setup.sh                    WSL/Linux setup script
├── README.md
└── configs/
    ├── yazan.omp.json          Oh My Posh prompt theme
    ├── powershell-profile.ps1  PowerShell override profile
    ├── windows-terminal.json   Windows Terminal settings
    └── cmd_profile.bat         CMD aliases + prompt
```

### Where configs get installed

| Config file | Installed to |
|-------------|-------------|
| `yazan.omp.json` | `~/Documents/PowerShell/yazan.omp.json` |
| `powershell-profile.ps1` | `~/Documents/PowerShell/profile.ps1` |
| `windows-terminal.json` | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal...\LocalState\settings.json` |
| `cmd_profile.bat` | `~/Documents/cmd_profile.bat` + `HKCU\...\Command Processor\AutoRun` |

---

## Windows Terminal Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `Ctrl+T` | New tab |
| `Ctrl+W` | Close pane |
| `Ctrl+1` – `4` | Switch to tab 1–4 |
| `Ctrl+Shift+P` | New PowerShell tab |
| `Ctrl+Shift+C` | New CMD tab |
| `Ctrl+Shift+D` | Duplicate tab |
| `Alt+Shift+−` | Split horizontal |
| `Alt+Shift+=` | Split vertical |
| `Alt+↑↓←→` | Move focus between panes |
| `Alt+Shift+↑↓←→` | Resize pane |
| `Ctrl+=` / `Ctrl+−` | Zoom font in/out |
| `Ctrl+0` | Reset font size |
| `F11` | Toggle fullscreen |
| `Ctrl+Shift+F` | Search |

---

## PowerShell Functions

The override profile adds these on top of [CTT's base profile](https://github.com/ChrisTitusTech/powershell-profile):

### Navigation & Files
| Command | Description |
|---------|-------------|
| `c.` | `code .` — open VS Code here |
| `e.` | `explorer .` — open Explorer here |
| `mkcd <dir>` | Create dir and cd into it |
| `proj <name>` | Create dir, cd, `git init` |
| `dirsize [path]` | Human-readable folder size |
| `ff <name>` | Find files recursively |

### Git
| Command | Description |
|---------|-------------|
| `gd` | `git diff` |
| `gds` | `git diff --staged` |
| `glog` | Pretty oneline graph (last 20) |
| `gundo` | Soft reset last commit |
| `gnew <branch>` | `git switch -c` |
| `gswitch <branch>` | `git switch` |
| `gstash` / `gpop` | Stash / pop |
| `gclean` | `git clean -fd` |
| `lazyg "msg"` | add → commit → push |

### System
| Command | Description |
|---------|-------------|
| `top [cpu\|mem]` | Top 15 processes |
| `ports` | Listening ports |
| `envs [filter]` | List env vars |
| `path` | PATH entries, one per line |
| `reload` | Reload profile without restart |
| `uptime` | System uptime |
| `pubip` | Your public IP |
| `flushdns` | Clear DNS cache |
| `sysinfo` | Full system info |

### Utilities
| Command | Description |
|---------|-------------|
| `weather [city]` | One-line weather |
| `weather2 [city]` | Full weather display |
| `serve [port]` | Quick HTTP server (default 3000) |
| `genpass [len]` | Random password, copies to clipboard |
| `b64enc / b64dec` | Base64 encode / decode |
| `jpp` | Pretty-print JSON (pipeline) |
| `admin-here` | Reopen current dir as admin |

### Inherited from CTT profile
`gs`, `ga`, `gc`, `gpush`, `gpull`, `gcl`, `gcom`, `la`, `ll`, `touch`, `which`, `grep`, `sed`, `head`, `tail`, `unzip`, `df`, `pkill`, `pgrep`, `k9`, `cpy`, `pst`, `hb`, `su`/`admin`, `docs`, `dtop`, `trash`, `nf`, `mkcd`, `ff`, `pubip`, `uptime`, `sysinfo`, `flushdns`, `ep` (edit profile), `vim`, `Show-Help`, `winutil`

---

## CMD Aliases

| Alias | Command |
|-------|---------|
| `ls`, `ll`, `la` | `dir /b`, `dir /a` |
| `cat` | `type` |
| `grep` | `findstr` |
| `which` | `where` |
| `touch` | `type nul >` |
| `cp`, `mv`, `rm` | `copy`, `move`, `del` |
| `..`, `...`, `....` | Navigate up |
| `~`, `home` | `cd %USERPROFILE%` |
| `docs`, `desktop`, `downloads` | Navigate to folders |
| `mkcd <dir>` | Create dir and enter |
| `gs`, `ga`, `gc`, `gp`, `gpull` | Git shortcuts |
| `glog`, `gd`, `gbranch`, `gundo` | More git |
| `lazyg "msg"` | add → commit → push |
| `pubip` | `curl ifconfig.me/ip` |
| `flushdns` | `ipconfig /flushdns` |
| `ports` | `netstat \| findstr LISTENING` |
| `history` | `doskey /history` |
| `e.` | `explorer .` |
| `code` | VS Code |

---

## Customization

### Change the prompt
Edit `configs/yazan.omp.json`. The [Oh My Posh theme docs](https://ohmyposh.dev/docs/configuration/overview) explain all options.

### Add PowerShell functions
Edit `configs/powershell-profile.ps1`. After editing, run `reload` in your shell or re-run `setup.ps1 -Force`.

### Change the color scheme
The **Catppuccin Mocha** palette is defined in `configs/windows-terminal.json` under `"schemes"`. Swap it out for any scheme from [Windows Terminal Themes](https://windowsterminalthemes.dev).

### Add CMD aliases
Edit `configs/cmd_profile.bat`. DOSKEY macros use `$*` for all args and `$1`–`$9` for individual args.

### WSL prompt
Run `p10k configure` to re-run the interactive Powerlevel10k wizard.

---

## Manual Installation (no script)

1. Install PowerShell 7: `winget install Microsoft.PowerShell`
2. Install Windows Terminal: `winget install Microsoft.WindowsTerminal`
3. Install Oh My Posh: `winget install JanDeDobbeleer.OhMyPosh`
4. Install font: `oh-my-posh font install CascadiaCode`
5. Install modules: `Install-Module PSReadLine, Terminal-Icons -Scope CurrentUser`
6. Install zoxide: `winget install ajeetdsouza.zoxide`
7. Copy `configs/yazan.omp.json` → `~/Documents/PowerShell/yazan.omp.json`
8. Copy `configs/powershell-profile.ps1` → `~/Documents/PowerShell/profile.ps1`
9. Copy `configs/cmd_profile.bat` → `~/Documents/cmd_profile.bat`
10. Copy `configs/windows-terminal.json` → Windows Terminal `settings.json`
11. Set CMD AutoRun: `Set-ItemProperty HKCU:\Software\Microsoft\Command Processor AutoRun "$HOME\Documents\cmd_profile.bat"`
