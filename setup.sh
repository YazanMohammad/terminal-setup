#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════
#  Terminal Setup — WSL / Linux
#
#  Installs: zsh, Oh My Zsh, Powerlevel10k, useful plugins,
#            zoxide, fzf, eza, bat  and writes a full .zshrc
#
#  Usage:
#    bash setup.sh
# ═══════════════════════════════════════════════════════════════
set -euo pipefail

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
GRAY='\033[0;90m'
RESET='\033[0m'

step() { echo -e "\n  ${CYAN}$*${RESET}"; }
ok()   { echo -e "    ${GREEN}✓ $*${RESET}"; }
skip() { echo -e "    ${GRAY}~ $*${RESET}"; }
warn() { echo -e "    ${YELLOW}! $*${RESET}"; }

cmd_exists() { command -v "$1" &>/dev/null; }

echo ""
echo -e "  ${CYAN}Terminal Setup — WSL / Linux${RESET}"
echo -e "  ─────────────────────────────────────"
echo ""

# ── 1. Update packages ────────────────────────────────────────────
step "Updating package list..."
sudo apt-get update -qq && ok "Package list updated" || warn "apt update had issues"

# ── 2. Zsh ────────────────────────────────────────────────────────
step "Installing Zsh..."
if cmd_exists zsh; then
    skip "zsh already installed ($(zsh --version | head -1))"
else
    sudo apt-get install -y zsh && ok "zsh installed"
fi

# ── 3. Oh My Zsh ──────────────────────────────────────────────────
step "Installing Oh My Zsh..."
if [ -d "$HOME/.oh-my-zsh" ]; then
    skip "Oh My Zsh already installed"
else
    RUNZSH=no CHSH=no \
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    ok "Oh My Zsh installed"
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# ── 4. Powerlevel10k ──────────────────────────────────────────────
step "Installing Powerlevel10k..."
if [ -d "$ZSH_CUSTOM/themes/powerlevel10k" ]; then
    skip "Powerlevel10k already installed"
else
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
        "$ZSH_CUSTOM/themes/powerlevel10k"
    ok "Powerlevel10k installed"
fi

# ── 5. Zsh plugins ────────────────────────────────────────────────
step "Installing Zsh plugins..."

install_zsh_plugin() {
    local name="$1" repo="$2"
    local dir="$ZSH_CUSTOM/plugins/$name"
    if [ -d "$dir" ]; then
        skip "$name already installed"
    else
        git clone --depth=1 "$repo" "$dir"
        ok "$name installed"
    fi
}

install_zsh_plugin zsh-autosuggestions    https://github.com/zsh-users/zsh-autosuggestions
install_zsh_plugin zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting
install_zsh_plugin zsh-completions        https://github.com/zsh-users/zsh-completions

# ── 6. zoxide ─────────────────────────────────────────────────────
step "Installing zoxide (smart cd)..."
if cmd_exists zoxide; then
    skip "zoxide already installed"
else
    curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash
    ok "zoxide installed"
fi

# ── 7. fzf ────────────────────────────────────────────────────────
step "Installing fzf (fuzzy finder)..."
if cmd_exists fzf; then
    skip "fzf already installed"
else
    sudo apt-get install -y fzf 2>/dev/null && ok "fzf installed" || warn "fzf unavailable via apt"
fi

# ── 8. eza (modern ls) ────────────────────────────────────────────
step "Installing eza (modern ls)..."
if cmd_exists eza; then
    skip "eza already installed"
else
    sudo apt-get install -y eza 2>/dev/null && ok "eza installed" || {
        warn "eza unavailable via apt — install cargo then: cargo install eza"
    }
fi

# ── 9. bat (better cat) ───────────────────────────────────────────
step "Installing bat (better cat)..."
if cmd_exists bat || cmd_exists batcat; then
    skip "bat already installed"
else
    sudo apt-get install -y bat 2>/dev/null && ok "bat installed" || warn "bat unavailable via apt"
fi

# ── 10. Write .zshrc ──────────────────────────────────────────────
step "Writing ~/.zshrc..."
ZSHRC="$HOME/.zshrc"

if [ -f "$ZSHRC" ] && ! grep -q "# terminal-setup" "$ZSHRC" 2>/dev/null; then
    cp "$ZSHRC" "$ZSHRC.bak.$(date +%Y%m%d%H%M%S)"
    ok "Backed up existing .zshrc"
fi

cat > "$ZSHRC" << 'EOF'
# terminal-setup — safe to edit
# ─── Oh My Zsh ──────────────────────────────────────────────
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
HIST_STAMPS="yyyy-mm-dd"

plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
    zsh-completions
    z
    sudo
)

source $ZSH/oh-my-zsh.sh

# ─── Powerlevel10k ──────────────────────────────────────────
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# ─── zoxide ─────────────────────────────────────────────────
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init --cmd z zsh)"
fi

# ─── fzf ────────────────────────────────────────────────────
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# ─── History ────────────────────────────────────────────────
HISTSIZE=100000
SAVEHIST=100000
setopt HIST_IGNORE_DUPS
setopt HIST_FIND_NO_DUPS
setopt SHARE_HISTORY

# ─── Navigation ─────────────────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'

mkcd() { mkdir -p "$1" && cd "$1"; }

# ─── Listing ────────────────────────────────────────────────
if command -v eza &>/dev/null; then
    alias ls='eza --icons'
    alias ll='eza -lah --icons --git'
    alias la='eza -lah --icons'
    alias lt='eza --tree --icons --level=2'
else
    alias ls='ls --color=auto'
    alias ll='ls -lAh'
    alias la='ls -lAh'
fi

# ─── cat replacement ────────────────────────────────────────
if command -v batcat &>/dev/null; then
    alias cat='batcat --paging=never'
elif command -v bat &>/dev/null; then
    alias cat='bat --paging=never'
fi

# ─── Git ────────────────────────────────────────────────────
alias gs='git status'
alias ga='git add .'
alias gc='git commit -m'
alias gp='git push'
alias gpull='git pull'
alias gd='git diff'
alias gds='git diff --staged'
alias glog='git log --oneline --graph --color --decorate -20'
alias gundo='git reset --soft HEAD~1'
alias gbranch='git branch -a'
alias gstash='git stash'
alias gpop='git stash pop'
alias gclean='git clean -fd'
lazyg() { git add . && git commit -m "$1" && git push; }

# ─── Utilities ──────────────────────────────────────────────
alias reload='source ~/.zshrc && echo "zshrc reloaded"'
alias path='echo $PATH | tr ":" "\n"'
alias weather='curl "https://wttr.in/?format=3"'
alias weather2='curl "https://wttr.in"'
alias pubip='curl -s https://ifconfig.me/ip'
alias ports='ss -tulpn | grep LISTEN'
alias flushdns='sudo systemd-resolve --flush-caches 2>/dev/null || sudo resolvectl flush-caches'
alias sysinfo='uname -a && lsb_release -a 2>/dev/null'
alias c.='code .'
alias dirsize='du -sh'

# ─── Functions ──────────────────────────────────────────────
proj()    { mkcd "$1" && git init && echo "Project $1 initialized"; }
serve()   { python3 -m http.server "${1:-3000}"; }
genpass() { tr -dc 'a-zA-Z0-9!@#$%^&*' < /dev/urandom | head -c "${1:-20}"; echo; }
b64enc()  { echo -n "$1" | base64; }
b64dec()  { echo -n "$1" | base64 -d; echo; }
top10mem(){ ps aux --sort=-%mem | head -11; }
top10cpu(){ ps aux --sort=-%cpu | head -11; }
extract() {
    case "$1" in
        *.tar.gz|*.tgz) tar xzf "$1" ;;
        *.tar.bz2)       tar xjf "$1" ;;
        *.zip)           unzip "$1"   ;;
        *.7z)            7z x "$1"    ;;
        *)               echo "Unknown archive: $1" ;;
    esac
}

# ─── Editor ─────────────────────────────────────────────────
if command -v nvim &>/dev/null; then
    export EDITOR=nvim
    alias vim=nvim
elif command -v vim &>/dev/null; then
    export EDITOR=vim
else
    export EDITOR=nano
fi

# ─── Greeting ───────────────────────────────────────────────
hour=$(date +%H)
if   [ "$hour" -lt  6 ]; then echo "  Night owl mode, $USER"
elif [ "$hour" -lt 12 ]; then echo "  Good morning, $USER"
elif [ "$hour" -lt 17 ]; then echo "  Good afternoon, $USER"
elif [ "$hour" -lt 21 ]; then echo "  Good evening, $USER"
else                          echo "  Late night grind, $USER"
fi
EOF

ok ".zshrc written"

# ── 11. Set zsh as default shell ──────────────────────────────────
step "Setting Zsh as default shell..."
if [ "$SHELL" = "$(which zsh)" ]; then
    skip "zsh is already the default shell"
else
    chsh -s "$(which zsh)" && ok "Default shell set to zsh (re-login to apply)"
fi

# ── Done ──────────────────────────────────────────────────────────
echo ""
echo -e "  ─────────────────────────────────────"
echo -e "  ${GREEN}WSL setup complete!${RESET}"
echo -e "  Run ${CYAN}p10k configure${RESET} to set up your prompt style."
echo -e "  Run ${CYAN}zsh${RESET} or open a new terminal to start using it."
echo ""
