# Load the shared interactive Bash configuration for login shells.
# macOS starts terminal sessions as login shells by default.

# Homebrew's own setup (PATH, MANPATH, HOMEBREW_PREFIX). It must run after
# macOS path_helper in /etc/profile, which puts /usr/bin and /bin (Bash 3.2)
# ahead of Homebrew in every login shell, including each tmux pane.
for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [ -x "$brew" ]; then
    eval "$("$brew" shellenv)"
    break
  fi
done
unset brew

if [ -f "$HOME/.bashrc" ]; then
  . "$HOME/.bashrc"
fi
