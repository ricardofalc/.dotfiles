# bashrc.d

`~/.bashrc` loads the `core/` layer, then the `optional/` layer, then
`~/.bashrc.local`. Files within a layer load alphabetically and must not
depend on each other's order.

The `core/` layer contains the portable shell baseline. The `optional/` layer
contains shared accelerators for platform and developer work. These optional
features remain in the repository, but must tolerate missing dependencies.

Put machine-, employer- and secret-specific config in `~/.bashrc.local`.

`core/prompt.bash` shows the time, the last three directories and Git state
from Git's own `__git_ps1` (`*` unstaged, `+` staged, `<`/`>`/`=` against the
upstream). `user@host` appears only over SSH or as root.

`core/history.bash` appends every command to `~/.bash_history` as soon as it
runs, so history from all tmux panes survives closing them. A running shell
keeps its own up-arrow history; new shells load the combined file. The file is
capped at 50,000 lines. Commands that start with a space are not saved.

`optional/kubeconfig.bash` provides `kubeconfig_select` and `kubeconfig_clear` for
choosing a kubeconfig in the current shell. The picker lists every context of
every file in `~/.kube`; the file's own `current-context` is not needed. The
choice sets `KUBECONFIG` and `KUBE_CONTEXT`, and the `kubectl` function adds
`--context` for this shell only. In tmux, the selected context is shown for
that pane only. `kubectl` requires a selected kubeconfig unless an
explicit `--context` or `--kubeconfig` is provided. `--context` uses
`~/.kube/config` for that command, even when another file is selected; an
explicit `--kubeconfig` takes precedence. Both `--flag value` and `--flag=value`
are supported. These one-command overrides leave the shell selection and its
tmux labels unchanged. Without a selection or explicit target, commands remain
blocked. K9s is not
wrapped: it uses the selected `KUBECONFIG` (not `KUBE_CONTEXT`) when set, or
defaults to `~/.kube/config` when unset.

`optional/talosconfig.bash` provides `talosconfig_select` (alias `tcs`) and
`talosconfig_clear`. The picker lists every context of the top-level files in
`~/.talos`, so a file with one context and a file with many both work, and
previews them offline. It exports `TALOSCONFIG` for the current shell only; for a
file with several contexts it also sets `TALOSCONTEXT`, which a small `talosctl`
function turns into `--context` for this shell, leaving the file's own current
context unchanged (an explicit `--context` still wins). In tmux the selected
context is shown for that pane. Without a selection `talosctl` uses
`~/.talos/config`. Unlike `kubectl`, an unselected shell is not blocked.

`optional/repo.bash` provides `repo [dir]`: an fzf picker over the Git
repositories under `dir` (default: the current directory) that changes into the
chosen one. Directories named in `~/.config/git-repos/skip` (one name relative
to `~/git` per line, local only) stay visible as a group root in `prefix + f` and
`Space fp` but their repositories are not listed there; `repo` still finds them.

`optional/worktree.bash` provides `wt [query]`: an fzf picker over all linked
Git worktrees under `~/git`, across every repository, that changes into the
chosen one. The list comes from `bin/git-worktrees`, which reads the `.git`
files of worktrees instead of running Git, so it takes well under a second. The
tmux project picker does not list worktrees. `wt` needs `git-worktrees` in
`PATH`, which `install-dotfiles` links into `~/.local/bin`.

`kube_namespace_select` and `kube_namespace_clear` manage a shell-local
namespace override. Both `k` and `kubectl` use that namespace unless a command
specifies `-n`, `--namespace`, or `--all-namespaces` (`-A`). An explicit
`--context` or `--kubeconfig` also bypasses the saved namespace override;
pass `-n` when needed for that target. The tmux label shows the saved shell
selection, not a one-off command's target or namespace.
Selecting or clearing a kubeconfig, or switching context
with `kubectl config use-context`, clears the namespace override. A manual
`KUBECONFIG` change is detected before the next `k`/`kubectl` command. The
namespace picker lists namespaces and previews pods using read-only requests.
The `ks`, `kns` and `kns-` aliases select a kubeconfig, select a namespace and
clear the namespace, respectively.

Tab completion for `k` and `kubectl` uses the selected namespace too, including
resource-name completion. Explicit namespace and target flags take precedence
for completion just as they do for normal commands. Resource-name completion
may make read-only requests to the selected cluster.

`optional/completion.bash` loads available Fedora or Homebrew Bash
completion and adds kubectl completion when those tools are present. Git
completion therefore remains optional and terminal-emulator independent.

`optional/opengitlab.bash` provides `opengitlab [--branch]`, which opens the
repository or current branch of the `origin` remote in Firefox.
