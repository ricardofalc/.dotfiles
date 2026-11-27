export EDITOR=vim
export VISUAL=vim
export SYSTEMD_EDITOR=/usr/bin/vim
export PATH="$HOME/.local/bin:$PATH"

# Shared fzf options (Nord colors) from .config/fzf/fzfrc.
if [ -r "$HOME/.config/fzf/fzfrc" ]; then
  export FZF_DEFAULT_OPTS_FILE="$HOME/.config/fzf/fzfrc"
fi

# Colored ls output.
if command -v dircolors >/dev/null 2>&1; then
  eval "$(dircolors -b)"
fi
