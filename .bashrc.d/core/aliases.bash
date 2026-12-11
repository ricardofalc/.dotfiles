# Aliases and functions.
alias c='clear'
alias pls='sudo !!'
alias h='history'
alias la='ls -AlL'
alias ll='ls -lh'
if command ls --color=auto >/dev/null 2>&1; then
  alias ls='ls --color=auto'
elif command ls -G >/dev/null 2>&1; then
  alias ls='ls -G'
fi
alias ..='cd ..'
alias ...='cd ../..'

alias grepo='cd ~/git'
if [ -d "$HOME/obsidian" ]; then
  alias obsidian='cd ~/obsidian'
fi

alias ff='firefox'
if [ "$(uname -s)" = Darwin ]; then
  firefox() {
    open -a Firefox "$@"
  }
else
  firefox() {
    command firefox "$@" & disown
  }
fi

ssh9090() {
  local server="$1"
  if [ -z "$server" ]; then
    echo "Usage: ssh9090 <servername>"
    return 1
  fi
  firefox "localhost:9090"
  echo "Starting SSH tunnel"
  ssh -L 9090:127.0.0.1:9090 "$server"
}

# Git command aliases.
alias gs='git status'
alias gclone='git clone'
alias ga='git add'
alias gc='git commit -m'
alias gp='git push'
alias gd='git diff'
alias gl='git log'

alias bytebitch='opencode'

alias t='talosctl'
alias tctl='talosctl'
