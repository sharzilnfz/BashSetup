# 🚀 BashSetup — Portable Dotfiles

My personal shell, editor, and terminal configuration — **one command to rule them all**.

## 📦 What's Inside

```
BashSetup/
├── bash/              # Bash config (.bashrc, .bash_profile)
├── zsh/               # Zsh config (.zshrc, .zprofile, .zshenv, .p10k.zsh)
├── git/               # Git config (.gitconfig)
├── tmux/              # Tmux config (.tmux.conf)
├── vim/               # Vim config (.vimrc)
├── starship/          # Starship prompt config (starship.toml)
├── install.sh         # 🔧 One-command installer
├── uninstall.sh       # 🗑️  Clean uninstaller
└── README.md
```

## ⚡ Quick Start

### On a new machine (e.g. uni lab PC):

```bash
# 1. Clone the repo
git clone https://github.com/sharzilnfz/BashSetup.git ~/BashSetup

# 2. Run the installer
cd ~/BashSetup
chmod +x install.sh
./install.sh
```

That's it! The installer will:

- ✅ Install missing tools (eza, bat, fzf, starship, tmux, neovim, zoxide)
- ✅ Install Oh-My-Bash + Oh-My-Zsh + Powerlevel10k + Zsh plugins
- ✅ Install vim-plug, TPM, and NVM
- ✅ Back up your existing configs (if any) to `~/.dotfiles_backup/`
- ✅ Symlink everything from this repo into your home directory

### Force mode (no prompts):

```bash
./install.sh --force
```

## 🗑️ Uninstall

```bash
./uninstall.sh
```

Removes all symlinks and optionally restores your original backed-up configs.

## 🛠️ Tools & Themes

| Tool                                                      | Purpose                           |
| --------------------------------------------------------- | --------------------------------- |
| [Oh-My-Bash](https://ohmybash.nntoan.com/)                | Bash framework                    |
| [Oh-My-Zsh](https://ohmyz.sh/)                            | Zsh framework                     |
| [Powerlevel10k](https://github.com/romkatv/powerlevel10k) | Zsh theme                         |
| [Starship](https://starship.rs/)                          | Cross-shell prompt (used in Bash) |
| [eza](https://github.com/eza-community/eza)               | Modern `ls` replacement           |
| [bat](https://github.com/sharkdp/bat)                     | Modern `cat` replacement          |
| [fzf](https://github.com/junegunn/fzf)                    | Fuzzy finder                      |
| [zoxide](https://github.com/ajeetdsouza/zoxide)           | Smarter `cd`                      |
| [tmux](https://github.com/tmux/tmux)                      | Terminal multiplexer              |
| [NvChad](https://nvchad.com/)                             | Neovim config                     |
| [Dracula](https://draculatheme.com/)                      | Vim theme                         |
| [Catppuccin](https://github.com/catppuccin/tmux)          | Tmux theme                        |

## 🔑 Key Aliases

```bash
ls  → eza --icons                    # Pretty file listing
ll  → eza -la --icons --git          # Detailed listing with git status
lt  → eza --tree --icons             # Tree view
cat → bat --paging=never             # Syntax-highlighted cat
gs  → git status
ga  → git add
gc  → git commit
gp  → git push
gl  → git pull
glog → git log --oneline --graph
..  → cd ..
... → cd ../..
```

## 📝 Notes

- **NvChad**: The Neovim config is already its own git repo (NvChad/starter). The installer clones it separately.
- **Nerd Fonts**: You need a [Nerd Font](https://www.nerdfonts.com/) installed for icons to render properly. Recommended: `MesloLGS NF` or `JetBrainsMono Nerd Font`.
- **Backups**: Every time you run `install.sh`, existing configs are backed up to `~/.dotfiles_backup/<timestamp>/`.

## 🖥️ Works On

- ✅ macOS (Homebrew)
- ✅ Linux — Ubuntu/Debian (apt)
- ✅ WSL2
