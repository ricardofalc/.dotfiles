# Optional Bash completion for Git and Kubernetes.
# Fedora often loads this system-wide; macOS/Homebrew usually needs this guard.
if [[ -n "${BASH_VERSION:-}" ]]; then
  completion_file=""
  kubectl_binary=""

  if [ -n "${HOMEBREW_PREFIX:-}" ]; then
    completion_file="$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh"
  elif [ -r /usr/share/bash-completion/bash_completion ]; then
    completion_file=/usr/share/bash-completion/bash_completion
  elif [ -r /etc/bash_completion ]; then
    completion_file=/etc/bash_completion
  fi

  if [ -r "$completion_file" ] && ! declare -F _completion_loader >/dev/null 2>&1; then
    . "$completion_file"
  fi

  # Load kubectl completion when the command provides it and the framework did
  # not already register it. This remains optional when kubectl is unavailable.
  kubectl_binary="$(type -P kubectl 2>/dev/null || true)"
  if [ -n "$kubectl_binary" ] && ! complete -p kubectl >/dev/null 2>&1; then
    if "$kubectl_binary" completion bash >/dev/null 2>&1; then
      source <("$kubectl_binary" completion bash)
    fi
  fi

  if declare -F __start_kubectl >/dev/null 2>&1; then
    complete -o default -F __start_kubectl k 2>/dev/null || true
  fi

  # Same for talosctl and its short aliases (t, tctl); the generated script
  # calls ${words[0]}, so aliases resolve to talosctl.
  talosctl_binary="$(type -P talosctl 2>/dev/null || true)"
  if [ -n "$talosctl_binary" ] && ! complete -p talosctl >/dev/null 2>&1; then
    if "$talosctl_binary" completion bash >/dev/null 2>&1; then
      source <("$talosctl_binary" completion bash)
    fi
  fi

  if declare -F __start_talosctl >/dev/null 2>&1; then
    complete -o default -F __start_talosctl t tctl 2>/dev/null || true
  fi
fi
unset completion_file
unset kubectl_binary
unset talosctl_binary
