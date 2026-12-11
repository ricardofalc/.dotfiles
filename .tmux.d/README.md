# tmux.d

`~/.tmux.conf` sets shared defaults, then loads `~/.tmux.local.conf`, then loads these modules.

Use `~/.tmux.local.conf` for machine-specific feature flags:

```tmux
set -g @tmux_enable_fzf 0
set -g @tmux_enable_wayland_clipboard 0
```

Use `~/.tmux.after.conf` for overrides that must run after all modules.

`prefix + s` opens the session tree with sessions collapsed and no preview
(`v` shows it), `prefix + w` with windows expanded and the preview shown
(`+`/`-` expand and collapse): sessions bright, windows blue,
panes aqua. `prefix + |` and `prefix + -` split side by side and below, like
`Space |` and `Space -` in Neovim. `prefix + f`, `prefix + Ctrl-f` and
`prefix + F` pick a repository under `~/git` (in a new window, pane or its own
session named after the repository) with its recent commits as preview.
`prefix + b`, `prefix + Ctrl-b` and `prefix + B` do the same for linked Git
worktrees of any repository under `~/git` (`bin/git-worktrees`): `b` switches to
the window already showing the worktree or opens a new one, `Ctrl-b` opens it in
a new pane, `B` in its own session. Worktrees are not listed by the repository
pickers.

The status bar displays the selected Kubernetes context and namespace for the
active pane. The shell helpers set only pane-local labels; kubeconfig paths
and contents are not stored in tmux's environment.

## Session persistence

The full dotfiles installer installs TPM, `tmux-resurrect` and
`tmux-continuum` after the theme. Continuum saves
the tmux layout periodically (15 minutes by default) and restores the last
snapshot when a new tmux server starts. Pane scrollback is included. tmux is
not automatically started at login: open a terminal and start tmux after a
reboot. Use `prefix + Ctrl-s` to save immediately and `prefix + Ctrl-r` to
restore manually. TPM uses `prefix + I` to install configured plugins.

Snapshots in `~/.tmux/resurrect/` can contain sensitive terminal output and
command lines. Keep this directory private and outside version control. The
layout, directories and scrollback can be restored, but process memory and
network connections cannot; some supported programs may be started again.

On a new machine, `--full` installs the configured repositories. If you use
`--minimal` or install the plugins manually, install TPM, reload the tmux config
and press `prefix + I`:

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
tmux source-file ~/.tmux.conf
```
