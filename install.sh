#!/usr/bin/env bash
# install.sh — symlink the files in this repo into their target locations.
#
# Idempotent: if a target is already the right symlink, it's skipped. If the
# target exists as a real file or as a different symlink, it's backed up to
# <target>.bak.<unix-timestamp> before being replaced.
#
# Run from anywhere: ./install.sh

set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"

link() {
  local src="$1" dst="$2"
  if [[ ! -e "$src" ]]; then
    echo "  ✗ missing source: $src" >&2
    return 1
  fi
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "  ✓ $dst (already linked)"
    return 0
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    local backup="$dst.bak.$(date +%s)"
    mv "$dst" "$backup"
    echo "  ↺ backed up: $dst → $backup"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "  → $dst"
}

check_deps() {
  # Hard: nothing in this repo works without these.
  local hard=(tmux fzf jq zoxide git)
  # Soft: the workflow assumes these — scripts don't crash but features break.
  local soft=(zeditor claude)
  # Optional: enables specific features (logs piping, db helper).
  local opt=(pino-pretty lando)

  local missing_hard=() missing_soft=() missing_opt=()
  for d in "${hard[@]}"; do command -v "$d" >/dev/null 2>&1 || missing_hard+=("$d"); done
  for d in "${soft[@]}"; do command -v "$d" >/dev/null 2>&1 || missing_soft+=("$d"); done
  for d in "${opt[@]}";  do command -v "$d" >/dev/null 2>&1 || missing_opt+=("$d"); done

  if (( ${#missing_hard[@]} == 0 && ${#missing_soft[@]} == 0 && ${#missing_opt[@]} == 0 )); then
    echo "  ✓ all dependencies present"
    return 0
  fi

  if (( ${#missing_hard[@]} > 0 )); then
    echo "  ✗ missing required: ${missing_hard[*]}"
    echo "    Arch: sudo pacman -S ${missing_hard[*]}"
  fi
  if (( ${#missing_soft[@]} > 0 )); then
    echo "  ⚠ missing workflow tools: ${missing_soft[*]}"
    for d in "${missing_soft[@]}"; do
      case "$d" in
        zeditor) echo "    zeditor  — Zed editor CLI (https://zed.dev — AUR: 'zed')" ;;
        claude)  echo "    claude   — Claude Code CLI (https://claude.com/claude-code)" ;;
      esac
    done
  fi
  if (( ${#missing_opt[@]} > 0 )); then
    echo "  ℹ missing optional: ${missing_opt[*]}"
    for d in "${missing_opt[@]}"; do
      case "$d" in
        pino-pretty) echo "    pino-pretty — auto-piped for *-api:serve targets in nxr (pnpm add -g pino-pretty, or workspace-local)" ;;
        lando)       echo "    lando       — used by nxr's custom:db-set-user (https://lando.dev)" ;;
      esac
    done
  fi

  # Nx itself comes from the workspace (node_modules/.bin/nx) or via npx,
  # so we don't probe for it system-wide.
}

echo "Installing from $REPO"
link "$REPO/tmux.conf"               "$HOME/.tmux.conf"
link "$REPO/bin/dev"                 "$HOME/.local/bin/dev"
link "$REPO/bin/nxr"                 "$HOME/.local/bin/nxr"
link "$REPO/bin/tmux-focus-zed"      "$HOME/.local/bin/tmux-focus-zed"
link "$REPO/bin/tmux-git-branch"     "$HOME/.local/bin/tmux-git-branch"

echo
echo "Checking dependencies"
check_deps

echo
echo "Done. To pick up the new tmux config in a running server:"
echo "  tmux source-file ~/.tmux.conf"
