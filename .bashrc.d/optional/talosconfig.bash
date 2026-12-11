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

talosconfig_select() {
  local no_context="[No context]"
  local selected context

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

  # Same layout as kubeconfig_select; the preview lists the file's contexts
  # without contacting a cluster. Only top-level files are talosconfigs.
  if ! selected="$({
    printf '%s\t%s\n' "$no_context" "$no_context"
    find "$HOME/.talos" -maxdepth 1 \( -type f -o -type l \) -print 2>/dev/null \
      | sed "s|^$HOME/.talos/||" | sort \
      | awk '{ printf "%s\t\033[90m~/.talos/\033[0m%s\n", $0, $0 }'
  } | fzf --ansi --delimiter='\t' --with-nth=2 --prompt='Talosconfig> ' \
      --header='[No context] clears the selection' \
      --preview="[ {1} = '$no_context' ] || command talosctl config contexts --talosconfig ~/.talos/{1}" \
      --preview-window='down,40%,nowrap' | cut -f1)"; then
    return 0
  fi

  [[ -n "$selected" ]] || return 0

  if [[ "$selected" == "$no_context" ]]; then
    talosconfig_clear
    return 0
  fi
  selected="$HOME/.talos/$selected"

  if ! context="$(__dotfiles_talosconfig_context "$selected")" || [[ -z "$context" ]]; then
    printf 'talosconfig_select: could not read a current context from %s.\n' "$selected" >&2
    return 1
  fi

  export TALOSCONFIG="$selected"
  __dotfiles_talosconfig_sync_tmux "$context"
  printf 'Talos context set to %s.\n' "$context"
}

talosconfig_clear() {
  unset TALOSCONFIG
  __dotfiles_talosconfig_sync_tmux
  printf 'Talos context cleared for this shell.\n'
}

alias tcs='talosconfig_select'
