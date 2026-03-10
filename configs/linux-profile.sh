#!/usr/bin/env sh
# ═══════════════════════════════════════════════════════════════
#  Yazan's Shell Profile  —  bash & zsh
#  Mirrors the Windows PowerShell profile.
#  Installed to: ~/.config/yazan/profile.sh
#  Sourced automatically from ~/.zshrc and ~/.bashrc
# ═══════════════════════════════════════════════════════════════

# ─── ZSH PLUGINS ──────────────────────────────────────────────
# Inline suggestions while you type (equivalent to PSReadLine predictions)
[ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ] && \
    source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[ -f ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh ] && \
    source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh

# Syntax highlighting while you type
[ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && \
    source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
[ -f ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && \
    source ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ─── HISTORY SEARCH ───────────────────────────────────────────
if [ -n "$ZSH_VERSION" ]; then
    HISTSIZE=100000
    SAVEHIST=100000
    setopt HIST_IGNORE_DUPS HIST_FIND_NO_DUPS SHARE_HISTORY
    # Up/Down filters history by what you've already typed
    autoload -U up-line-or-beginning-search down-line-or-beginning-search
    zle -N up-line-or-beginning-search
    zle -N down-line-or-beginning-search
    bindkey "^[[A" up-line-or-beginning-search
    bindkey "^[[B" down-line-or-beginning-search
    bindkey "^[[Z" reverse-menu-complete   # Shift+Tab cycles backwards
    # Enable menu-style tab completion
    autoload -Uz compinit && compinit -C
    zstyle ':completion:*' menu select
    zstyle ':completion:*' list-colors ''
elif [ -n "$BASH_VERSION" ]; then
    HISTSIZE=10000
    HISTFILESIZE=20000
    HISTCONTROL=ignoredups:erasedups
    shopt -s histappend
    bind '"\e[A": history-search-backward' 2>/dev/null
    bind '"\e[B": history-search-forward'  2>/dev/null
    bind 'TAB:menu-complete'               2>/dev/null
    bind 'set show-all-if-ambiguous on'    2>/dev/null
fi

# ─── LS WITH ICONS ────────────────────────────────────────────
# eza  → modern ls with Nerd Font icons + git status
# lsd  → similar; fallback if eza unavailable
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons'
    alias ll='eza -lh  --icons --git'
    alias la='eza -lha --icons --git'
    alias lt='eza --tree --icons --level=2'
    alias ld='eza -d */ --icons'
elif command -v lsd >/dev/null 2>&1; then
    alias ls='lsd'
    alias ll='lsd -lh'
    alias la='lsd -lha'
    alias lt='lsd --tree'
    alias ld='lsd -d */'
else
    alias ls='ls --color=auto'
    alias ll='ls -lh --color=auto'
    alias la='ls -lha --color=auto'
fi

# bat  → better cat with syntax highlighting
if command -v batcat >/dev/null 2>&1; then
    alias cat='batcat --paging=never'
elif command -v bat >/dev/null 2>&1; then
    alias cat='bat --paging=never'
fi

# ─── NAVIGATION ───────────────────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
mkcd() { mkdir -p "$1" && cd "$1" || return; }

# ─── FZF ──────────────────────────────────────────────────────
if command -v fzf >/dev/null 2>&1; then
    # Catppuccin Mocha color scheme — matches Windows Terminal
    export FZF_DEFAULT_OPTS="
        --color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8
        --color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc
        --color=marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8
        --height=40% --layout=reverse --border"
    [ -n "$ZSH_VERSION"  ] && [ -f ~/.fzf.zsh  ] && source ~/.fzf.zsh
    [ -n "$BASH_VERSION" ] && [ -f ~/.fzf.bash ] && source ~/.fzf.bash
fi

# ─── ZOXIDE (cached) ──────────────────────────────────────────
# Cache the init script — regenerate only when zoxide binary changes
if command -v zoxide >/dev/null 2>&1; then
    _z_shell="bash"; [ -n "$ZSH_VERSION" ] && _z_shell="zsh"
    _z_cache="${TMPDIR:-/tmp}/zoxide_init_${USER}_${_z_shell}.sh"
    _z_exe="$(command -v zoxide)"
    if [ ! -f "$_z_cache" ] || [ "$_z_exe" -nt "$_z_cache" ]; then
        zoxide init "$_z_shell" > "$_z_cache" 2>/dev/null
    fi
    # shellcheck source=/dev/null
    . "$_z_cache"
    unset _z_cache _z_exe _z_shell
fi

# ─── THEME (cached) ───────────────────────────────────────────
# Cache oh-my-posh init output — regenerate only when theme file changes
if command -v oh-my-posh >/dev/null 2>&1; then
    _omp_shell="bash"; [ -n "$ZSH_VERSION" ] && _omp_shell="zsh"
    _omp_theme="${XDG_CONFIG_HOME:-$HOME/.config}/ohmyposh/yazan.omp.json"
    _omp_cache="${TMPDIR:-/tmp}/omp_init_${USER}_${_omp_shell}.sh"
    if [ -f "$_omp_theme" ]; then
        if [ ! -f "$_omp_cache" ] || [ "$_omp_theme" -nt "$_omp_cache" ]; then
            oh-my-posh init "$_omp_shell" --config "$_omp_theme" > "$_omp_cache" 2>/dev/null
        fi
        # shellcheck source=/dev/null
        . "$_omp_cache"
    fi
    unset _omp_shell _omp_theme _omp_cache
fi

# ─── EXTRA FUNCTIONS ──────────────────────────────────────────

# Reload profile
reload() { . "${XDG_CONFIG_HOME:-$HOME/.config}/yazan/profile.sh" && echo "  Profile reloaded"; }

# Show PATH entries one per line, highlight missing ones
path() {
    echo "$PATH" | tr ':' '\n' | while IFS= read -r p; do
        [ -d "$p" ] && printf '\033[0;36m%s\033[0m\n' "$p" \
                    || printf '\033[0;90m%s\033[0m\n' "$p"
    done
}

# Weather
weather()  { curl -s "https://wttr.in/${1:-}?format=3"; }
weather2() { curl -s "https://wttr.in/${1:-}"; }

# Directory size
dirsize() { du -sh "${1:-.}" 2>/dev/null | awk '{print "  " $1}'; }

# Extract any archive
extract() {
    case "$1" in
        *.tar.gz|*.tgz) tar -xzf "$1" ;;
        *.tar.bz2)       tar -xjf "$1" ;;
        *.tar.xz)        tar -xJf "$1" ;;
        *.zip)           unzip "$1" ;;
        *.7z)            7z x "$1" ;;
        *.rar)           unrar x "$1" ;;
        *)               echo "Unknown archive format: $1" ;;
    esac
}

# Create project folder, cd into it, init git
proj() { mkcd "$1" && git init && echo "  Project '$1' initialized"; }

# Quick HTTP server
serve() {
    local port="${1:-3000}"
    echo "  Serving on http://localhost:$port  (Ctrl+C to stop)"
    if   command -v npx     >/dev/null 2>&1; then npx http-server -p "$port"
    elif command -v python3 >/dev/null 2>&1; then python3 -m http.server "$port"
    elif command -v python  >/dev/null 2>&1; then python  -m http.server "$port"
    else echo "No http server found (install Node or Python)"; fi
}

# Pretty-print JSON
jpp() { python3 -m json.tool 2>/dev/null || python -m json.tool; }

# Open current dir
alias c.='code .'
alias e.='xdg-open . 2>/dev/null || open . 2>/dev/null'

# Editor
if   command -v nvim >/dev/null 2>&1; then export EDITOR=nvim; alias vim=nvim
elif command -v vim  >/dev/null 2>&1; then export EDITOR=vim
else                                       export EDITOR=nano; fi

# ─── GIT SHORTCUTS ────────────────────────────────────────────
alias gd='git diff'
alias gds='git diff --staged'
alias glog='git log --oneline --graph --color --decorate -20'
alias gundo='git reset --soft HEAD~1'
alias gbranch='git branch -a'
gswitch() { git switch "$1"; }
gnew()    { git switch -c "$1"; }
alias gstash='git stash'
alias gpop='git stash pop'
alias gclean='git clean -fd'
lazyg()   { git add . && git commit -m "$1" && git push; }

# ─── UTILITIES ────────────────────────────────────────────────
alias ports='ss -tlnp 2>/dev/null || netstat -tlnp 2>/dev/null'
alias pubip='curl -s https://ifconfig.me/ip'
envs() { env | grep -i "${1:-}" | sort; }
b64enc() { printf '%s' "$1" | base64; }
b64dec() { printf '%s' "$1" | base64 -d; echo; }
genpass() {
    local len="${1:-20}"
    local pass; pass=$(tr -dc 'a-zA-Z0-9!@#$%^&*' < /dev/urandom | head -c "$len")
    printf '  %s  (copied)\n' "$pass"
    printf '%s' "$pass" | xclip -selection clipboard 2>/dev/null \
        || printf '%s' "$pass" | xsel --clipboard      2>/dev/null \
        || printf '%s' "$pass" | pbcopy                2>/dev/null \
        || true
}
top10mem() { ps aux --sort=-%mem | head -11; }
top10cpu() { ps aux --sort=-%cpu | head -11; }

# ─── STARTUP GREETING ─────────────────────────────────────────
# Only in interactive terminals
if [ -t 1 ]; then
    _hour=$(date +%H)
    if   [ "$_hour" -lt  6 ]; then _greet="Night owl mode"
    elif [ "$_hour" -lt 12 ]; then _greet="Good morning"
    elif [ "$_hour" -lt 17 ]; then _greet="Good afternoon"
    elif [ "$_hour" -lt 21 ]; then _greet="Good evening"
    else                           _greet="Late night grind"; fi
    printf '\033[0;35m  %s, %s\033[0m\n' "$_greet" "$USER"
    unset _hour _greet
fi
