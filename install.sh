#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── Colors ────────────────────────────────────────────────────────────────────

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ── Logging ───────────────────────────────────────────────────────────────────

info()    { printf "  ${CYAN}·${RESET} %s\n" "$*"; }
success() { printf "  ${GREEN}✓${RESET} %s\n" "$*"; }
warn()    { printf "  ${YELLOW}!${RESET} %s\n" "$*"; }
error()   { printf "  ${RED}✗${RESET} %s\n" "$*" >&2; exit 1; }
header()  { printf "\n${BOLD}── %s${RESET}\n" "$*"; }

# ── Flags ─────────────────────────────────────────────────────────────────────

SKIP_BREW=false
SKIP_MACOS=false
SKIP_VSCODE=false

for arg in "$@"; do
  case "$arg" in
    --skip-brew)   SKIP_BREW=true ;;
    --skip-macos)  SKIP_MACOS=true ;;
    --skip-vscode) SKIP_VSCODE=true ;;
    --help | -h)
      printf "Usage: %s [--skip-brew] [--skip-macos] [--skip-vscode]\n" "$(basename "$0")"
      exit 0
      ;;
    *) error "Unknown flag: $arg" ;;
  esac
done

# ── Symlink helper ────────────────────────────────────────────────────────────
#
# link <src> <dst>
#   - Skips if dst already points to src (idempotent).
#   - Backs up any existing file/symlink with a timestamp before replacing.

link() {
  local src="$1" dst="$2"

  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    info "Already linked: $dst"
    return
  fi

  if [[ -e "$dst" || -L "$dst" ]]; then
    local bak
    bak="${dst}.bak.$(date +%Y%m%d_%H%M%S)"
    mv "$dst" "$bak"
    warn "Backed up existing file: $bak"
  fi

  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  success "Linked: $dst → $src"
}

# ── Homebrew ──────────────────────────────────────────────────────────────────

if [[ "$SKIP_BREW" == false ]]; then
  header "Homebrew"

  if ! command -v brew &>/dev/null; then
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    # Apple Silicon: add brew to PATH for the remainder of this session
    if [[ -x /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
    success "Homebrew installed"
  else
    info "Homebrew already installed"
  fi

  info "Installing packages from Brewfile..."
  brew bundle --file="$DOTFILES/Brewfile"
  success "Packages installed"
fi

# ── Folders ───────────────────────────────────────────────────────────────────

header "Folders"
bash "$DOTFILES/scripts/folders.sh"

# ── Symlinks ──────────────────────────────────────────────────────────────────

header "Symlinking configs"

link "$DOTFILES/zsh/.zshrc"     "$HOME/.zshrc"
link "$DOTFILES/git/.gitconfig" "$HOME/.gitconfig"

# ── VS Code ───────────────────────────────────────────────────────────────────

if [[ "$SKIP_VSCODE" == false ]]; then
  header "VS Code"

  if ! command -v code &>/dev/null; then
    warn "code CLI not found — skipping VS Code setup"
  else
    link "$DOTFILES/vscode/settings.json" \
      "$HOME/Library/Application Support/Code/User/settings.json"

    info "Installing extensions..."
    ext_count=0
    ext_failed=0
    while IFS= read -r ext || [[ -n "$ext" ]]; do
      [[ -z "$ext" || "$ext" == \#* ]] && continue
      if code --install-extension "$ext" &>/dev/null; then
        (( ext_count++ )) || true
      else
        warn "Failed to install: $ext"
        (( ext_failed++ )) || true
      fi
    done < "$DOTFILES/vscode/extensions.txt"
    success "Extensions installed/verified ($ext_count)"
    [[ $ext_failed -gt 0 ]] && warn "$ext_failed extension(s) failed"
  fi
fi

# ── macOS defaults ────────────────────────────────────────────────────────────

if [[ "$SKIP_MACOS" == false ]]; then
  header "macOS defaults"

  if [[ "$(uname -s)" != "Darwin" ]]; then
    warn "Not macOS — skipping"
  elif [[ -f "$DOTFILES/macos/defaults.sh" ]]; then
    info "Applying macOS system preferences..."
    bash "$DOTFILES/macos/defaults.sh"
    success "macOS defaults applied"
  else
    warn "macos/defaults.sh not found — skipping (create it to configure macOS defaults)"
  fi
fi

# ── Done ──────────────────────────────────────────────────────────────────────

header "Done"
success "Dotfiles installed. Reload your shell with: exec \$SHELL"
