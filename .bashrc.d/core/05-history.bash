# Shared command history across tmux panes and terminals.
# Append each command to the history file as soon as it runs, so closing or
# killing a pane loses nothing. A running shell keeps its own history; new
# shells start with the combined file.
HISTSIZE=10000
HISTFILESIZE=50000
HISTCONTROL=ignoreboth
HISTTIMEFORMAT='%F %T '
shopt -s histappend

if [[ ${PROMPT_COMMAND:-} != *"history -a"* ]]; then
  PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi
