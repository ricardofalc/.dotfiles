# Per-shell Talos config selection and tmux pane status.

__dotfiles_talosconfig_sync_tmux() {
  local context="${1:-}"

  [[ -n "${TMUX_PANE:-}" ]] || return 0
  command -v tmux >/dev/null 2>&1 || return 0

  if [[ -z "${TALOSCONFIG:-}" ]]; then
    command tmux set-option -p -u -t "$TMUX_PANE" @talos_context >/dev/null 2>&1 || true
  else
    # Keep arbitrary context names from being interpreted as tmux format strings.
    context="${context//[^[:alnum:]_.:@+-]/_}"
    context="${context:0:40}"
    command tmux set-option -p -t "$TMUX_PANE" @talos_context "${context:-context-unavailable}" >/dev/null 2>&1 || true
  fi

  command tmux refresh-client -S >/dev/null 2>&1 || true
}

# Prints the current context of a talosconfig file; reads the file only.
__dotfiles_talosconfig_context() {
  command talosctl --talosconfig "$1" config contexts 2>/dev/null \
    | awk '$1 == "*" { print $2; exit }'
}

# Lists the context names of a talosconfig file; reads the file only.
__dotfiles_talosconfig_contexts() {
  command talosctl --talosconfig "$1" config contexts 2>/dev/null \
    | awk 'NR > 1 { print ($1 == "*" ? $2 : $1) }'
}

# For a file with several contexts the picker sets TALOSCONTEXT, so this shell
# uses that context without changing the file's own current context.
talosctl() {
  local arg
  if [[ -n "${TALOSCONTEXT:-}" ]]; then
    for arg in "$@"; do
      if [[ "$arg" == --context || "$arg" == --context=* ]]; then
        command talosctl "$@"
        return
      fi
    done
    command talosctl --context "$TALOSCONTEXT" "$@"
    return
  fi
  command talosctl "$@"
}

talosconfig_select() {
  local no_context="[No context]"
  local selected context file

  if ! command -v fzf >/dev/null 2>&1; then
    printf 'talosconfig_select: fzf is required.\n' >&2
    return 127
  fi

  if ! command -v talosctl >/dev/null 2>&1; then
    printf 'talosconfig_select: talosctl is required.\n' >&2
    return 127
  fi

  if [[ ! -d "$HOME/.talos" ]]; then
    printf 'talosconfig_select: %s/.talos does not exist.\n' "$HOME" >&2
    return 1
  fi

  # One line per context: a file with one context gives one line, a file with
  # several gives one line each. Only top-level files are talosconfigs.
  if ! selected="$({
    printf '%s\t%s\t%s\n' "$no_context" "" "$no_context"
    local file name
    while IFS= read -r file; do
      while IFS= read -r name; do
        printf '%s\t%s\t%s \033[90m(%s)\033[0m\n' "$file" "$name" "$name" "$file"
      done < <(__dotfiles_talosconfig_contexts "$HOME/.talos/$file")
    done < <(find "$HOME/.talos" -maxdepth 1 \( -type f -o -type l \) -print 2>/dev/null \
      | sed "s|^$HOME/.talos/||" | sort)
  } | fzf --ansi --delimiter='\t' --with-nth=3 --prompt='Talosconfig> ' \
      --header='[No context] clears the selection' \
      --preview="[ {1} = '$no_context' ] || command talosctl config contexts --talosconfig ~/.talos/{1}" \
      --preview-window='down,40%,nowrap')"; then
    return 0
  fi

  [[ -n "$selected" ]] || return 0
  file="$(cut -f1 <<<"$selected")"
  context="$(cut -f2 <<<"$selected")"

  if [[ "$file" == "$no_context" ]]; then
    talosconfig_clear
    return 0
  fi
  file="$HOME/.talos/$file"

  # With several contexts the chosen one is used through TALOSCONTEXT.
  if (($(__dotfiles_talosconfig_contexts "$file" | wc -l) > 1)); then
    export TALOSCONTEXT="$context"
  else
    unset TALOSCONTEXT
    context="$(__dotfiles_talosconfig_context "$file")"
  fi

  if [[ -z "$context" ]]; then
    printf 'talosconfig_select: could not read a context from %s.\n' "$file" >&2
    return 1
  fi

  export TALOSCONFIG="$file"
  __dotfiles_talosconfig_sync_tmux "$context"
  printf 'Talos context set to %s.\n' "$context"
}

talosconfig_clear() {
  unset TALOSCONFIG TALOSCONTEXT
  __dotfiles_talosconfig_sync_tmux
  printf 'Talos context cleared for this shell.\n'
}

alias tcs='talosconfig_select'
