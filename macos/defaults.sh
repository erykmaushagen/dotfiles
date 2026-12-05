#!/usr/bin/env bash
set -euo pipefail

# ── Logging (mirrors install.sh) ──────────────────────────────────────────────

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

info()    { printf "  ${CYAN}·${RESET} %s\n" "$*"; }
success() { printf "  ${GREEN}✓${RESET} %s\n" "$*"; }
warn()    { printf "  ${YELLOW}!${RESET} %s\n" "$*"; }
header()  { printf "\n${BOLD}── %s${RESET}\n" "$*"; }

# ── Dock ──────────────────────────────────────────────────────────────────────

header "Dock"

# Hide the Dock when not in use, reclaiming the screen space.
defaults write com.apple.dock autohide -bool true

# Remove the delay before the Dock appears on hover (default: 0.5 s).
# Setting to 0 makes it appear instantly.
defaults write com.apple.dock autohide-delay -float 0

# Speed up the slide-in/out animation (default: 0.5 s).
# Lower value = snappier animation.
defaults write com.apple.dock autohide-time-modifier -float 0.3

success "Dock"

# ── Keyboard ──────────────────────────────────────────────────────────────────

header "Keyboard"

# How fast a held key repeats once it starts repeating.
# Unit: 15 ms per step. 2 = 30 ms (very fast). Default: 6 (90 ms).
# Requires logout to take effect.
defaults write NSGlobalDomain KeyRepeat -int 2

# How long to hold a key before it starts repeating.
# Unit: 15 ms per step. 15 = 225 ms. Default: 68 (≈ 1 s).
# Requires logout to take effect.
defaults write NSGlobalDomain InitialKeyRepeat -int 15

success "Keyboard"

# ── Finder ────────────────────────────────────────────────────────────────────

header "Finder"

# Show files and folders whose names begin with a dot (e.g. .zshrc, .git).
# Without this, macOS hides them in Finder windows.
defaults write com.apple.finder AppleShowAllFiles -bool true

# Show the full filename extension for every file (e.g. "report.pdf" not "report").
# Applies system-wide, not just in Finder.
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

success "Finder"

# ── Screenshots ───────────────────────────────────────────────────────────────

header "Screenshots"

# Create the target folder if it does not already exist.
mkdir -p "${HOME}/Pictures/Screenshots"
info "Created ${HOME}/Pictures/Screenshots"

# Change where macOS saves screenshots (Cmd+Shift+3/4/5).
# Default: ~/Desktop.
defaults write com.apple.screencapture location -string "${HOME}/Pictures/Screenshots"

# Set the screenshot file format.
# Options: png, jpg, pdf, gif, bmp, tiff.
# PNG is lossless and the macOS default, but this makes it explicit.
defaults write com.apple.screencapture type -string "png"

success "Screenshots"

# ── Restart affected apps ─────────────────────────────────────────────────────

header "Restarting apps"

# Dock picks up autohide and animation changes.
# Finder picks up hidden-files and extension visibility changes.
# SystemUIServer handles the screenshot location/format preferences.
for app in "Dock" "Finder" "SystemUIServer"; do
  if killall "${app}" &>/dev/null; then
    info "Restarted ${app}"
  else
    warn "${app} was not running — skipping"
  fi
done

success "macOS defaults applied (keyboard changes require logout)"
