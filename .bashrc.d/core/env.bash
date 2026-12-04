export EDITOR=vim
export VISUAL=vim
export SYSTEMD_EDITOR=/usr/bin/vim
export PATH="$HOME/.local/bin:$PATH"

# Let gpg-agent's pinentry prompt in this terminal when signing commits.
GPG_TTY="$(tty)"
export GPG_TTY

# Colored ls output.
if command -v dircolors >/dev/null 2>&1; then
  eval "$(dircolors -b)"
fi
