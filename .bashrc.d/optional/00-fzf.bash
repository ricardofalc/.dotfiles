# Optional fzf integration.
# The portable shell core does not require fzf to be installed.
if [ -r "$HOME/.config/fzf/fzfrc" ]; then
  export FZF_DEFAULT_OPTS_FILE="$HOME/.config/fzf/fzfrc"
fi
