# ============================================================
# .bashrc — Interactive shell configuration
# ============================================================

# Only run in interactive sessions
case $- in
  *i*) ;;
    *) return;;
esac

# ============================================================
# OH-MY-BASH
# ============================================================
export OSH="$HOME/.oh-my-bash"
OSH_THEME="font"
OMB_CASE_SENSITIVE="true"
OMB_HYPHEN_SENSITIVE="false"
ENABLE_CORRECTION="true"
OMB_USE_SUDO=true

completions=(
  git
  composer
)

aliases=(
  general
)

plugins=(
  git
  bashmarks
)

source "$OSH"/oh-my-bash.sh

# ============================================================
# HOMEBREW
# ============================================================
if [[ -f /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# ============================================================
# PATH
# ============================================================
export PATH="$HOME/.local/bin:$PATH"

# ============================================================
# NVM (lazy-loaded for faster startup)
# ============================================================
export NVM_DIR="$HOME/.nvm"
nvm() {
  unset -f nvm node npm npx
  [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"
  nvm "$@"
}
node() { nvm use default >/dev/null 2>&1; unset -f node; node "$@"; }
npm()  { nvm use default >/dev/null 2>&1; unset -f npm;  npm  "$@"; }
npx()  { nvm use default >/dev/null 2>&1; unset -f npx;  npx  "$@"; }

# ============================================================
# ALIASES
# ============================================================

# Python
alias python=python3
alias pip=pip3

# Modern CLI replacements
alias ls='eza --icons --group-directories-first'
alias ll='eza -la --icons --group-directories-first --git'
alias lt='eza --tree --icons --level=2'
alias cat='bat --paging=never --style=plain'
alias catn='bat --paging=never'
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias mkdir='mkdir -pv'
alias cls='clear'

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# Git shortcuts
alias g='git'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git pull'
alias glog='git log --oneline --graph --decorate'

# Misc
alias reload='source ~/.bashrc'
alias path='echo $PATH | tr ":" "\n"'  # Print PATH entries one per line

# ============================================================
# HISTORY
# ============================================================
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth:erasedups   # No duplicates, ignore lines starting with space
shopt -s histappend                 # Append to history, don't overwrite

# ============================================================
# SHELL OPTIONS
# ============================================================
shopt -s cdspell        # Auto-correct minor typos in cd
shopt -s checkwinsize   # Update LINES/COLUMNS after each command
shopt -s globstar       # Enable ** glob pattern

# ============================================================
# FZF
# ============================================================
if command -v fzf &>/dev/null; then
  eval "$(fzf --bash)"
  export FZF_DEFAULT_OPTS='
    --height=40%
    --layout=reverse
    --border=rounded
    --prompt="  "
    --pointer="➜"
    --marker="✓"
    --color=bg+:#363a4f,bg:#24273a,spinner:#f4dbd6,hl:#ed8796
    --color=fg:#cad3f5,header:#ed8796,info:#c6a0f6,pointer:#f4dbd6
    --color=marker:#f4dbd6,fg+:#cad3f5,prompt:#c6a0f6,hl+:#ed8796
  '
fi

# ============================================================
# KEYBINDINGS (Ghostty + bash fixes)
# ============================================================
bind '"\\e\\x7f": backward-kill-word'   # Option+Backspace
bind '"\\e[1;3D": backward-word'        # Option+Left
bind '"\\e[1;3C": forward-word'         # Option+Right
bind '"\\e\\eOD": backward-word'
bind '"\\e\\eOC": forward-word'
bind '"\\e[1;9D": beginning-of-line'    # Cmd+Left
bind '"\\e[1;9C": end-of-line'          # Cmd+Right

# ============================================================
# STARSHIP PROMPT
# ============================================================
if command -v starship &>/dev/null; then
  eval "$(starship init bash)"
fi
