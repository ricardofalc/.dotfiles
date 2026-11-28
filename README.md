# Dotfiles

Install the shared shell, tmux, Vim, Ghostty, Vicinae and VS Code configuration
on a fresh Fedora or macOS machine:

```bash
git clone https://github.com/ricardofalc/.dotfiles.git ~/git/personal/.dotfiles
cd ~/git/personal/.dotfiles
./bin/install-dotfiles
```

Use `--minimal` to link the configuration without installing packages or
optional integrations. Use `--full` to explicitly install the complete local
workstation and platform-tooling setup, including TPM and the configured tmux
plugins; the default remains full for backward compatibility.

The installer makes timestamped backups before replacing existing files. On
macOS it installs Homebrew Bash and makes it the default login shell. Use
`--no-shell-change` to keep the current shell, `--skip-devops-tools` to skip
the extra DevOps tooling, or `--dry-run` to inspect the actions first.

## Philosophy

This repository has a minimal, portable Unix-oriented core plus optional shared
tooling for infrastructure, platform engineering and developer enablement. It
is intended to remain useful in restricted Linux and SSH environments, while
additional tools can make local development and platform work faster.

Useful generic tooling belongs in this repository. The portable core must not
depend on it, but the tooling itself should remain available and versioned here.

Shared configuration should be safe to use across machines and workplaces.
Machine-specific, personal, secret and employer-related settings belong in
local override files such as `~/.bashrc.local`, `~/.vimrc.local`,
`~/.tmux.local.conf` and `~/.tmux.after.conf`; these files are intentionally not
committed.

For example, generic Kubernetes helpers and fzf/tmux workflows belong here;
internal cluster paths, employer aliases, credentials and private repository
locations belong in local overrides.

See [docs/PHILOSOPHY.md](docs/PHILOSOPHY.md) for the design rationale and
[AGENTS.md](AGENTS.md) for repository guidance.

On Fedora, the installer installs Vicinae from its COPR repository, keeps any
existing launcher installed, installs and enables the official Vicinae GNOME
extension when GNOME is detected, configures the Deep Nord theme, and pins
window search as the first favorite. GNOME autostart and global shortcuts are
not enabled by default; `--enable-vicinae-gnome-shortcut` is an explicit opt-in.
Vicinae's browser integration still requires installing its official browser
extension in Chrome/Brave/Firefox.
