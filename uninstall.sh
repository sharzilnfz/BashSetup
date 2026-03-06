#!/usr/bin/env bash
# ============================================================
#  BashSetup — Uninstaller
#  Removes symlinks and restores backups if available
# ============================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

info()    { echo -e "${BLUE}[INFO]${NC}  $*"; }
success() { echo -e "${GREEN}[  OK]${NC}  $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_BASE="$HOME/.dotfiles_backup"

echo ""
echo -e "${BOLD}${RED}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║       🗑️  BashSetup Uninstaller 🗑️       ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"
echo ""

read -rp "$(echo -e "${CYAN}This will remove all dotfile symlinks. Continue? [y/N] ${NC}")" answer
[[ ! "$answer" =~ ^[Yy]$ ]] && echo "Aborted." && exit 0

# Files to unlink
FILES=(
  "$HOME/.bashrc"
  "$HOME/.bash_profile"
  "$HOME/.zshrc"
  "$HOME/.zprofile"
  "$HOME/.zshenv"
  "$HOME/.p10k.zsh"
  "$HOME/.gitconfig"
  "$HOME/.tmux.conf"
  "$HOME/.vimrc"
  "$HOME/.config/starship.toml"
)

for f in "${FILES[@]}"; do
  if [[ -L "$f" ]]; then
    rm "$f"
    success "Removed symlink: $f"
  elif [[ -e "$f" ]]; then
    warn "Skipped $f (not a symlink — might be your original file)"
  fi
done

# Check for backups
if [[ -d "$BACKUP_BASE" ]]; then
  echo ""
  info "Found backups in $BACKUP_BASE:"
  ls -1 "$BACKUP_BASE"
  echo ""
  read -rp "$(echo -e "${CYAN}Restore the most recent backup? [y/N] ${NC}")" restore
  if [[ "$restore" =~ ^[Yy]$ ]]; then
    LATEST=$(ls -1t "$BACKUP_BASE" | head -1)
    for f in "$BACKUP_BASE/$LATEST"/.*; do
      [[ -f "$f" ]] || continue
      cp "$f" "$HOME/"
      success "Restored: $(basename "$f")"
    done
  fi
fi

echo ""
success "Uninstall complete. Restart your terminal."
echo ""
