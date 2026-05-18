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

echo "Installing from $REPO"
link "$REPO/tmux.conf"               "$HOME/.tmux.conf"
link "$REPO/bin/dev"                 "$HOME/.local/bin/dev"
link "$REPO/bin/nxr"                 "$HOME/.local/bin/nxr"
link "$REPO/bin/tmux-focus-zed"      "$HOME/.local/bin/tmux-focus-zed"
link "$REPO/bin/tmux-git-branch"     "$HOME/.local/bin/tmux-git-branch"

echo
echo "Done. To pick up the new tmux config in a running server:"
echo "  tmux source-file ~/.tmux.conf"
