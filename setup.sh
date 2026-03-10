#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════
#  Yazan's Linux / WSL Terminal Setup
#
#  Installs: zsh, oh-my-posh, zoxide, fzf, eza, bat,
#            zsh-autosuggestions, zsh-syntax-highlighting,
#            CaskaydiaCove Nerd Font
#  Copies config files and wires up ~/.zshrc and ~/.bashrc
#
#  Usage:
#    bash setup.sh            # normal run (skips existing files)
#    bash setup.sh --force    # overwrite existing config files
# ═══════════════════════════════════════════════════════════════
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$SCRIPT_DIR/configs"
FORCE="${1:-}"
ERR_COUNT=0

# ─── Colors ───────────────────────────────────────────────────
CYAN='\033[0;36m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
RED='\033[0;31m';  GRAY='\033[0;90m';  MAGENTA='\033[0;35m'
RESET='\033[0m'

step() { printf "\n  ${CYAN}%s${RESET}\n" "$*"; }
ok()   { printf "    ${GREEN}%s${RESET}\n" "$*"; }
skip() { printf "    ${GRAY}~ %s${RESET}\n" "$*"; }
warn() { printf "    ${YELLOW}! %s${RESET}\n" "$*"; }
fail() { printf "    ${RED}x %s${RESET}\n" "$*"; ((ERR_COUNT++)) || true; }
has()  { command -v "$1" >/dev/null 2>&1; }

printf "\n  ${MAGENTA}Terminal Setup for Linux / WSL${RESET}\n"
printf "  -----------------------------------------\n\n"

# ── 0. Detect package manager ─────────────────────────────────
step "Detecting package manager..."
if   has apt-get; then PM="apt";    INSTALL="sudo apt-get install -y -qq"
elif has pacman;  then PM="pacman"; INSTALL="sudo pacman -S --noconfirm --needed"
elif has dnf;     then PM="dnf";    INSTALL="sudo dnf install -y -q"
elif has brew;    then PM="brew";   INSTALL="brew install"
else fail "No supported package manager (apt/pacman/dnf/brew)"; exit 1; fi
ok "Package manager: $PM"

pkg_install() {
    local cmd="$1"; shift
    # Accept distro-specific package names: apt pacman dnf brew
    local pkg_apt="${1:-$cmd}" pkg_pac="${2:-$cmd}" pkg_dnf="${3:-$cmd}" pkg_brew="${4:-$cmd}"
    if has "$cmd"; then skip "$cmd already installed"; return; fi
    printf "    Installing %s ..." "$cmd"
    case "$PM" in
        apt)    $INSTALL "$pkg_apt"  >/dev/null 2>&1 ;;
        pacman) $INSTALL "$pkg_pac"  >/dev/null 2>&1 ;;
        dnf)    $INSTALL "$pkg_dnf"  >/dev/null 2>&1 ;;
        brew)   $INSTALL "$pkg_brew" >/dev/null 2>&1 ;;
    esac
    if has "$cmd"; then printf " ${GREEN}done${RESET}\n"
    else printf " ${RED}FAILED${RESET}\n"; ((ERR_COUNT++)) || true; fi
}

# ── 1. Core shell & tools ─────────────────────────────────────
step "Installing core tools..."

[ "$PM" = "apt" ] && sudo apt-get update -qq >/dev/null 2>&1

pkg_install zsh   zsh       zsh     zsh     zsh
pkg_install git   git       git     git     git
pkg_install curl  curl      curl    curl    curl
pkg_install fzf   fzf       fzf     fzf     fzf

# eza — modern ls with icons (preferred over lsd)
if ! has eza && ! has lsd; then
    printf "    Installing eza ..."
    if [ "$PM" = "apt" ]; then
        # eza is in Ubuntu 24.04+ / Debian bookworm; fall back to cargo if missing
        sudo apt-get install -y -qq eza >/dev/null 2>&1 || {
            if has cargo; then
                cargo install eza >/dev/null 2>&1 && printf " ${GREEN}done (cargo)${RESET}\n" || \
                { printf " ${RED}FAILED${RESET}\n"; ((ERR_COUNT++)) || true; }
            else
                printf " ${YELLOW}skipped (apt: not found; install cargo for eza)${RESET}\n"
            fi
        } && has eza && printf " ${GREEN}done${RESET}\n"
    else
        case "$PM" in
            pacman) $INSTALL eza >/dev/null 2>&1 ;;
            dnf)    $INSTALL eza >/dev/null 2>&1 ;;
            brew)   $INSTALL eza >/dev/null 2>&1 ;;
        esac
        has eza && printf " ${GREEN}done${RESET}\n" || printf " ${RED}FAILED${RESET}\n"
    fi
else
    skip "eza/lsd already installed"
fi

# bat — better cat
if ! has bat && ! has batcat; then
    printf "    Installing bat ..."
    case "$PM" in
        apt)    $INSTALL bat  >/dev/null 2>&1 || $INSTALL batcat >/dev/null 2>&1 ;;
        pacman) $INSTALL bat  >/dev/null 2>&1 ;;
        dnf)    $INSTALL bat  >/dev/null 2>&1 ;;
        brew)   $INSTALL bat  >/dev/null 2>&1 ;;
    esac
    (has bat || has batcat) && printf " ${GREEN}done${RESET}\n" || printf " ${RED}FAILED${RESET}\n"
else
    skip "bat already installed"
fi

# ── 2. Oh My Posh ─────────────────────────────────────────────
step "Installing Oh My Posh..."
if has oh-my-posh; then
    skip "oh-my-posh already installed"
else
    curl -s https://ohmyposh.dev/install.sh | bash -s -- -d "$HOME/.local/bin" >/dev/null 2>&1
    export PATH="$HOME/.local/bin:$PATH"
    has oh-my-posh && ok "oh-my-posh installed to ~/.local/bin" || fail "oh-my-posh install failed"
fi

# ── 3. zoxide ─────────────────────────────────────────────────
step "Installing zoxide..."
if has zoxide; then
    skip "zoxide already installed"
else
    curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh \
        | bash >/dev/null 2>&1
    export PATH="$HOME/.local/bin:$PATH"
    has zoxide && ok "zoxide installed" || fail "zoxide install failed"
fi

# ── 4. Zsh plugins ────────────────────────────────────────────
step "Installing Zsh plugins..."
ZSH_PLUGIN_DIR="$HOME/.zsh"
mkdir -p "$ZSH_PLUGIN_DIR"

install_zsh_plugin() {
    local name="$1" repo="$2"
    if [ -d "$ZSH_PLUGIN_DIR/$name" ]; then
        skip "$name already installed"
    else
        printf "    Installing %s ..." "$name"
        git clone --depth=1 "$repo" "$ZSH_PLUGIN_DIR/$name" >/dev/null 2>&1 \
            && printf " ${GREEN}done${RESET}\n" \
            || { printf " ${RED}FAILED${RESET}\n"; ((ERR_COUNT++)) || true; }
    fi
}

install_zsh_plugin zsh-autosuggestions    https://github.com/zsh-users/zsh-autosuggestions
install_zsh_plugin zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting

# ── 5. Nerd Font ──────────────────────────────────────────────
step "Installing CaskaydiaCove Nerd Font..."
if fc-list 2>/dev/null | grep -qi "CaskaydiaCove\|CascadiaCode"; then
    skip "CaskaydiaCove NF already installed"
elif has oh-my-posh; then
    oh-my-posh font install CascadiaCode >/dev/null 2>&1 \
        && fc-cache -f "$HOME/.local/share/fonts" 2>/dev/null \
        && ok "CaskaydiaCove NF installed" \
        || warn "Font install failed — install manually from nerdfonts.com"
else
    warn "oh-my-posh not found — install CaskaydiaCove NF manually"
fi

# ── 6. Copy config files ──────────────────────────────────────
step "Copying configuration files..."

OMP_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/ohmyposh"
YAZAN_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/yazan"
mkdir -p "$OMP_CONFIG_DIR" "$YAZAN_CONFIG_DIR"

copy_config() {
    local src="$CONFIG_DIR/$1" dst="$2" label="$3"
    if [ ! -f "$src" ]; then fail "Source not found: $src"; return; fi
    mkdir -p "$(dirname "$dst")"
    if [ -f "$dst" ] && [ "$FORCE" != "--force" ]; then
        skip "$label already exists  (use --force to overwrite)"
    else
        cp "$src" "$dst"
        ok "$label  ->  $dst"
    fi
}

copy_config "yazan.omp.json"   "$OMP_CONFIG_DIR/yazan.omp.json"    "OMP theme"
copy_config "linux-profile.sh" "$YAZAN_CONFIG_DIR/profile.sh"      "Shell profile"

# ── 7. Wire up profile ────────────────────────────────────────
step "Wiring up shell profile..."

PROFILE_SRC="${XDG_CONFIG_HOME:-$HOME/.config}/yazan/profile.sh"
PROFILE_LINE="[ -f \"$PROFILE_SRC\" ] && . \"$PROFILE_SRC\""
PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'

wire_shell() {
    local rc="$1"
    # Create the rc file if it doesn't exist
    [ -f "$rc" ] || touch "$rc"
    # Ensure ~/.local/bin is in PATH
    if ! grep -q '\.local/bin' "$rc" 2>/dev/null; then
        printf '\n%s\n' "$PATH_LINE" >> "$rc"
        ok "Added ~/.local/bin to PATH in $rc"
    fi
    # Source the profile
    if grep -q 'yazan/profile.sh' "$rc" 2>/dev/null; then
        skip "$rc already sources the profile"
    else
        printf '\n# Yazan terminal profile\n%s\n' "$PROFILE_LINE" >> "$rc"
        ok "Added source line to $rc"
    fi
}

wire_shell "$HOME/.zshrc"
wire_shell "$HOME/.bashrc"

# ── 8. Set zsh as default shell ───────────────────────────────
step "Setting Zsh as default shell..."
if [ "$SHELL" = "$(command -v zsh 2>/dev/null)" ]; then
    skip "zsh is already the default shell"
elif has zsh; then
    chsh -s "$(command -v zsh)" \
        && ok "Default shell set to zsh  (re-login to apply)" \
        || warn "Could not set zsh as default — run: chsh -s \$(which zsh)"
else
    warn "zsh not found — skipping default shell change"
fi

# ── Done ──────────────────────────────────────────────────────
printf "\n  -----------------------------------------\n"
if [ "$ERR_COUNT" -eq 0 ]; then
    printf "  ${GREEN}All done! Open a new terminal to see everything.${RESET}\n"
    printf "  Run ${CYAN}zsh${RESET} now or re-login to start using zsh.\n"
else
    printf "  ${YELLOW}Done with %d warning(s) — check output above.${RESET}\n" "$ERR_COUNT"
fi
printf "\n"
