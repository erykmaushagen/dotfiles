#!/usr/bin/env bash
set -euo pipefail

# ── Logging (mirrors install.sh) ──────────────────────────────────────────────

GREEN='\033[0;32m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

info()    { printf "  ${CYAN}·${RESET} %s\n" "$*"; }
success() { printf "  ${GREEN}✓${RESET} %s\n" "$*"; }
header()  { printf "\n${BOLD}── %s${RESET}\n" "$*"; }

# ── Helper ────────────────────────────────────────────────────────────────────

make_dir() {
  if [[ -d "$1" ]]; then
    info "Already exists: $1"
  else
    mkdir -p "$1"
    success "Created: $1"
  fi
}

# ── Projects ──────────────────────────────────────────────────────────────────

header "Projects"

make_dir "${HOME}/Projects"

# ── Uni ───────────────────────────────────────────────────────────────────────

header "Uni"

make_dir "${HOME}/Uni/WS24_25"
make_dir "${HOME}/Uni/SS25"
make_dir "${HOME}/Uni/WS25_26"
make_dir "${HOME}/Uni/SS26"

# ── Screenshots ───────────────────────────────────────────────────────────────

header "Screenshots"

make_dir "${HOME}/Pictures/Screenshots"
