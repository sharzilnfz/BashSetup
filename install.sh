#!/usr/bin/env bash
# ============================================================
#  BashSetup — One-command dotfiles installer
#  Usage: ./install.sh          (interactive — asks before each step)
#         ./install.sh --force  (overwrites everything, no prompts)
# ============================================================

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"
FORCE=false

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Parse flags
for arg in "$@"; do
  case $arg in
    --force|-f) FORCE=true ;;
  esac
done

# ── Helpers ──────────────────────────────────────────────────

info()    { echo -e "${BLUE}[INFO]${NC}  $*"; }
success() { echo -e "${GREEN}[  OK]${NC}  $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error()   { echo -e "${RED}[ ERR]${NC}  $*"; }

confirm() {
  if $FORCE; then return 0; fi
  read -rp "$(echo -e "${CYAN}[????]${NC}  $1 [y/N] ")" answer
  [[ "$answer" =~ ^[Yy]$ ]]
}

backup_and_link() {
  local src="$1"
  local dest="$2"

  # If dest already points to src, skip
  if [[ -L "$dest" ]] && [[ "$(readlink "$dest")" == "$src" ]]; then
    success "Already linked: $dest → $src"
    return
  fi

  # Backup existing file/directory
  if [[ -e "$dest" ]] || [[ -L "$dest" ]]; then
    mkdir -p "$BACKUP_DIR"
    mv "$dest" "$BACKUP_DIR/"
    warn "Backed up existing $(basename "$dest") → $BACKUP_DIR/"
  fi

  # Create parent directory if needed
  mkdir -p "$(dirname "$dest")"

  # Create symlink
  ln -sf "$src" "$dest"
  success "Linked: $dest → $src"
}

# ── Banner ───────────────────────────────────────────────────

echo ""
echo -e "${BOLD}${CYAN}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║         🚀 BashSetup Installer 🚀        ║"
echo "  ║      Portable Dotfiles by @nafisX        ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"
echo ""

# ── Step 1: Install Dependencies ────────────────────────────

install_deps() {
  info "Checking for required tools..."

  local tools=(eza bat fzf starship tmux neovim zoxide)
  local missing=()

  for tool in "${tools[@]}"; do
    if ! command -v "$tool" &>/dev/null; then
      # neovim binary is 'nvim' not 'neovim'
      if [[ "$tool" == "neovim" ]] && command -v nvim &>/dev/null; then
        continue
      fi
      missing+=("$tool")
    fi
  done

  if [[ ${#missing[@]} -eq 0 ]]; then
    success "All tools already installed!"
    return
  fi

  warn "Missing tools: ${missing[*]}"

  if command -v brew &>/dev/null; then
    if confirm "Install missing tools via Homebrew?"; then
      brew install "${missing[@]}"
      success "Tools installed via Homebrew!"
    fi
  elif command -v apt &>/dev/null; then
    info "Detected apt (Debian/Ubuntu). Some tools need special repos."
    if confirm "Install available tools via apt?"; then
      sudo apt update
      # Map brew names to apt names
      local apt_pkgs=()
      for tool in "${missing[@]}"; do
        case "$tool" in
          bat)      apt_pkgs+=("bat") ;;
          fzf)      apt_pkgs+=("fzf") ;;
          tmux)     apt_pkgs+=("tmux") ;;
          neovim)   apt_pkgs+=("neovim") ;;
          zoxide)   apt_pkgs+=("zoxide") ;;
          eza)
            info "eza: Install manually — https://github.com/eza-community/eza"
            ;;
          starship)
            info "Installing starship via official script..."
            curl -sS https://starship.rs/install.sh | sh
            ;;
        esac
      done
      if [[ ${#apt_pkgs[@]} -gt 0 ]]; then
        sudo apt install -y "${apt_pkgs[@]}"
      fi
      success "Available tools installed!"
    fi
  else
    warn "No supported package manager found. Please install manually:"
    for tool in "${missing[@]}"; do
      echo "  • $tool"
    done
  fi
}

# ── Step 2: Install Oh-My-Bash ───────────────────────────────

install_oh_my_bash() {
  if [[ -d "$HOME/.oh-my-bash" ]]; then
    success "Oh-My-Bash already installed."
  else
    if confirm "Install Oh-My-Bash?"; then
      bash -c "$(curl -fsSL https://raw.githubusercontent.com/ohmybash/oh-my-bash/master/tools/install.sh)" --unattended
      success "Oh-My-Bash installed!"
    fi
  fi
}

# ── Step 3: Install Oh-My-Zsh + plugins ─────────────────────

install_oh_my_zsh() {
  if [[ -d "$HOME/.oh-my-zsh" ]]; then
    success "Oh-My-Zsh already installed."
  else
    if confirm "Install Oh-My-Zsh?"; then
      sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
      success "Oh-My-Zsh installed!"
    fi
  fi

  # Powerlevel10k
  local p10k_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
  if [[ -d "$p10k_dir" ]]; then
    success "Powerlevel10k already installed."
  else
    if confirm "Install Powerlevel10k theme?"; then
      git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k_dir"
      success "Powerlevel10k installed!"
    fi
  fi

  # Zsh plugins
  local custom_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins"

  local -A zsh_plugins=(
    ["zsh-autosuggestions"]="https://github.com/zsh-users/zsh-autosuggestions"
    ["zsh-syntax-highlighting"]="https://github.com/zsh-users/zsh-syntax-highlighting"
    ["fast-syntax-highlighting"]="https://github.com/zdharma-continuum/fast-syntax-highlighting"
    ["zsh-autocomplete"]="https://github.com/marlonrichert/zsh-autocomplete"
  )

  for plugin in "${!zsh_plugins[@]}"; do
    if [[ -d "$custom_dir/$plugin" ]]; then
      success "Zsh plugin '$plugin' already installed."
    else
      if confirm "Install Zsh plugin '$plugin'?"; then
        git clone --depth=1 "${zsh_plugins[$plugin]}" "$custom_dir/$plugin"
        success "'$plugin' installed!"
      fi
    fi
  done
}

# ── Step 4: Install Vim-Plug & plugins ───────────────────────

install_vim_plug() {
  if [[ -f "$HOME/.vim/autoload/plug.vim" ]]; then
    success "vim-plug already installed."
  else
    if confirm "Install vim-plug (Vim plugin manager)?"; then
      curl -fLo "$HOME/.vim/autoload/plug.vim" --create-dirs \
        https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
      success "vim-plug installed!"
    fi
  fi
}

# ── Step 5: Install TPM (Tmux Plugin Manager) ───────────────

install_tpm() {
  if [[ -d "$HOME/.tmux/plugins/tpm" ]]; then
    success "TPM already installed."
  else
    if confirm "Install TPM (Tmux Plugin Manager)?"; then
      git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
      success "TPM installed! Run 'prefix + I' inside tmux to install plugins."
    fi
  fi
}

# ── Step 6: Install NVM ─────────────────────────────────────

install_nvm() {
  if [[ -d "$HOME/.nvm" ]]; then
    success "NVM already installed."
  else
    if confirm "Install NVM (Node Version Manager)?"; then
      curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
      success "NVM installed!"
    fi
  fi
}

# ── Step 7: Symlink all dotfiles ─────────────────────────────

link_dotfiles() {
  info "Linking dotfiles..."

  # Bash
  backup_and_link "$DOTFILES_DIR/bash/.bashrc"        "$HOME/.bashrc"
  backup_and_link "$DOTFILES_DIR/bash/.bash_profile"   "$HOME/.bash_profile"

  # Zsh
  backup_and_link "$DOTFILES_DIR/zsh/.zshrc"           "$HOME/.zshrc"
  backup_and_link "$DOTFILES_DIR/zsh/.zprofile"        "$HOME/.zprofile"
  backup_and_link "$DOTFILES_DIR/zsh/.zshenv"          "$HOME/.zshenv"
  backup_and_link "$DOTFILES_DIR/zsh/.p10k.zsh"        "$HOME/.p10k.zsh"

  # Git
  backup_and_link "$DOTFILES_DIR/git/.gitconfig"       "$HOME/.gitconfig"

  # Tmux
  backup_and_link "$DOTFILES_DIR/tmux/.tmux.conf"      "$HOME/.tmux.conf"

  # Vim
  backup_and_link "$DOTFILES_DIR/vim/.vimrc"           "$HOME/.vimrc"

  # Starship
  mkdir -p "$HOME/.config"
  backup_and_link "$DOTFILES_DIR/starship/starship.toml" "$HOME/.config/starship.toml"

  echo ""
  success "All dotfiles linked! ✨"
}

# ── Step 8: NvChad (Neovim config) ──────────────────────────

install_nvchad() {
  if [[ -d "$HOME/.config/nvim" ]]; then
    success "Neovim config already exists at ~/.config/nvim"
    info "If you want a fresh NvChad install, back it up and re-run."
  else
    if confirm "Install NvChad (Neovim config)?"; then
      git clone https://github.com/NvChad/starter "$HOME/.config/nvim"
      success "NvChad installed! Run 'nvim' to complete setup."
    fi
  fi
}

# ── Main ─────────────────────────────────────────────────────

main() {
  if confirm "Install/update CLI tools (eza, bat, fzf, starship, etc.)?"; then
    install_deps
  fi

  echo ""

  if confirm "Install shell frameworks (Oh-My-Bash, Oh-My-Zsh, plugins)?"; then
    install_oh_my_bash
    install_oh_my_zsh
  fi

  echo ""

  if confirm "Install editor/terminal tools (vim-plug, TPM, NVM)?"; then
    install_vim_plug
    install_tpm
    install_nvm
  fi

  echo ""

  if confirm "Install NvChad (Neovim configuration)?"; then
    install_nvchad
  fi

  echo ""

  if confirm "Link all dotfiles to home directory?"; then
    link_dotfiles
  fi

  # Post-install: Vim plugins
  if [[ -f "$HOME/.vim/autoload/plug.vim" ]]; then
    if confirm "Install Vim plugins now?"; then
      vim +PlugInstall +qall 2>/dev/null
      success "Vim plugins installed!"
    fi
  fi

  echo ""
  echo -e "${BOLD}${GREEN}"
  echo "  ╔══════════════════════════════════════════╗"
  echo "  ║        ✅ Setup Complete! ✅              ║"
  echo "  ╚══════════════════════════════════════════╝"
  echo -e "${NC}"
  echo ""
  info "Backup of previous configs: $BACKUP_DIR"
  info "To apply changes, restart your terminal or run:"
  echo -e "    ${CYAN}source ~/.bashrc${NC}   (for Bash)"
  echo -e "    ${CYAN}source ~/.zshrc${NC}    (for Zsh)"
  echo ""
  info "Don't forget:"
  echo "  • In tmux: Press ${BOLD}prefix + I${NC} to install tmux plugins"
  echo "  • In nvim: Run ${BOLD}:Lazy sync${NC} to install neovim plugins"
  echo ""
}

main
