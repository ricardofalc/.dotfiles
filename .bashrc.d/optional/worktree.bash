# wt: pick any Git worktree under ~/git (all repositories) and cd into it.

wt() {
  local selected

  if ! command -v fzf >/dev/null 2>&1; then
    printf 'wt: fzf is required.\n' >&2
    return 127
  fi
  if ! command -v git-worktrees >/dev/null 2>&1; then
    printf 'wt: git-worktrees not found in PATH (run install-dotfiles).\n' >&2
    return 127
  fi

  if ! selected="$(git-worktrees | fzf --ansi --delimiter='\t' --with-nth=2 \
      --prompt='Worktree> ' ${1:+--query="$1"} \
      --preview="git -C {1} log --color=always -n 20 --format='%C(yellow)%h%C(reset) %s %C(brightblack)%cr%C(reset)' 2>/dev/null" \
      --preview-window='right,50%,<60(down,40%)' | cut -f1)"; then
    return 0
  fi

  [[ -n "$selected" ]] || return 0
  cd -- "$selected" || return 1
}
