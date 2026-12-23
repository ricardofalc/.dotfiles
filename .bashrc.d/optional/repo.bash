# repo [dir]: pick a Git repository under dir (default: the current directory),
# including directories that git-repos skips, and cd into it.

repo() {
  local selected dir="${1:-$PWD}"

  if ! command -v fzf >/dev/null 2>&1; then
    printf 'repo: fzf is required.\n' >&2
    return 127
  fi
  if ! command -v git-repos >/dev/null 2>&1; then
    printf 'repo: git-repos not found in PATH (run install-dotfiles).\n' >&2
    return 127
  fi
  if [[ ! -d "$dir" ]]; then
    printf 'repo: %s is not a directory.\n' "$dir" >&2
    return 1
  fi

  if ! selected="$(git-repos "$dir" | fzf --ansi --delimiter='\t' --with-nth=2 \
      --prompt='Repo> ' \
      --preview="git -C {1} log --color=always -n 40 --format='%C(yellow)%h%C(reset) %s %C(brightblack)%cr%C(reset)' 2>/dev/null || ls -1 {1}" \
      --preview-window='right,50%,<60(down,40%)' | cut -f1)"; then
    return 0
  fi

  [[ -n "$selected" ]] || return 0
  cd -- "$selected" || return 1
}
