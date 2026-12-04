# Prompt: [user@host] time path (git state), command on the next line.
# user@host only appears over SSH or as root, the only places it adds anything.

# __git_ps1 ships with Git; the path differs per distribution.
for git_prompt in \
  /usr/share/git-core/contrib/completion/git-prompt.sh \
  /usr/lib/git-core/git-sh-prompt \
  /opt/homebrew/etc/bash_completion.d/git-prompt.sh \
  /usr/local/etc/bash_completion.d/git-prompt.sh \
  /Library/Developer/CommandLineTools/usr/share/git-core/git-prompt.sh; do
  if [ -r "$git_prompt" ]; then
    # shellcheck source=/dev/null
    . "$git_prompt"
    break
  fi
done
unset git_prompt

if ! declare -F __git_ps1 >/dev/null; then
  __git_ps1() {
    local branch
    branch="$(git symbolic-ref --short HEAD 2>/dev/null)" || return 0
    printf ' (%s)' "$branch"
  }
fi

# * unstaged, + staged, < behind, > ahead, = in sync with upstream.
# shellcheck disable=SC2034  # read by __git_ps1
GIT_PS1_SHOWDIRTYSTATE=1
# shellcheck disable=SC2034
GIT_PS1_SHOWUPSTREAM=auto
PROMPT_DIRTRIM=3

# ANSI colors, so the terminal theme decides the exact shades. Gruvbox orange
# is not one of them: true color where the terminal reports it, else the
# nearest of the 256 colors.
orange='38;5;208'
case ${COLORTERM:-} in truecolor | 24bit) orange='38;2;254;128;25' ;; esac
PS1=
if [ -n "${SSH_CONNECTION:-}" ] || [ "$EUID" -eq 0 ]; then
  PS1='\[\e[94m\]\u\[\e[90m\]@\[\e[94m\]\h '
fi
# Yellow path and orange Git state, so the prompt never puts green next to
# red Git output.
PS1+='\[\e[90m\]\t \[\e[93m\]\w\[\e['"$orange"'m\]$(__git_ps1 " (%s)")\[\e[m\]\n\$ '
unset orange
