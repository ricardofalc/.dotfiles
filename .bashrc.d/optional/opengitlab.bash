# opengitlab [--branch|-b] [remote]: open the repository (or current branch)
# of an HTTPS or SSH remote in Firefox. Works for GitLab and GitHub hosts.
opengitlab() {
  local open_branch=0
  if [[ "${1:-}" == --branch || "${1:-}" == -b ]]; then
    open_branch=1
    shift
  fi
  local remote="${1:-origin}"
  local url host path address scheme

  if [[ $# -gt 1 || "$remote" == -* ]]; then
    printf 'Usage: opengitlab [--branch|-b] [remote-name]\n' >&2
    return 2
  fi

  if ! url="$(git remote get-url "$remote" 2>/dev/null)"; then
    printf 'opengitlab: run inside a Git repository with a configured %s remote.\n' "$remote" >&2
    return 1
  fi

  case "$url" in
    http://*|https://*)
      scheme="${url%%://*}"
      address="${url#*://}"
      host="${address%%/*}"
      host="${host##*@}"
      path="${address#*/}"
      url="$scheme://$host/${path%.git}"
      ;;
    ssh://*)
      address="${url#ssh://}"
      host="${address%%/*}"
      host="${host##*@}"
      host="${host%%:*}"
      path="${address#*/}"
      url="https://$host/${path%.git}"
      ;;
    *@*:*)
      host="${url%%:*}"
      host="${host##*@}"
      path="${url#*:}"
      url="https://$host/${path%.git}"
      ;;
    *)
      printf 'opengitlab: unsupported remote URL; expected HTTPS or SSH.\n' >&2
      return 1
      ;;
  esac

  if [[ "$open_branch" -eq 1 ]]; then
    local branch encoded="" char hex i
    local LC_ALL=C
    if ! branch="$(git symbolic-ref --quiet --short HEAD)"; then
      printf 'opengitlab: detached HEAD; check out a branch first.\n' >&2
      return 1
    fi
    # Encode the branch as a single URL path component, including slashes.
    for ((i=0; i<${#branch}; i++)); do
      char="${branch:i:1}"
      case "$char" in
        [a-zA-Z0-9.~_-]) encoded+="$char" ;;
        *) printf -v hex '%%%02X' "'$char"; encoded+="$hex" ;;
      esac
    done
    url="$url/-/tree/$encoded"
  fi

  firefox "$url"
}
