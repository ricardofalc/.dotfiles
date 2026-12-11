# Dotfiles

Install the shared shell, tmux, Vim, Neovim, Ghostty, Vicinae and VS Code
configuration on a fresh Fedora or macOS machine:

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
committed. Git identities and signing keys stay in `~/.gitconfig.github` and
`~/.gitconfig.work` (see `.gitconfig.local.example`); everything else a new
machine needs is in this repository.

For example, generic Kubernetes helpers and fzf/tmux workflows belong here;
internal cluster paths, employer aliases, credentials and private repository
locations belong in local overrides.

See [docs/PHILOSOPHY.md](docs/PHILOSOPHY.md) for the design rationale and
[AGENTS.md](AGENTS.md) for repository guidance.

On Fedora, `--full` runs `bin/install-vicinae`: it installs Vicinae from its
COPR repository, keeps any existing launcher installed, installs and enables
the official Vicinae GNOME extension when GNOME is detected, selects Vicinae's
bundled Gruvbox Dark theme, and pins window search as the first favorite.
GNOME autostart and global shortcuts are not enabled by default;
`--enable-vicinae-gnome-shortcut` is an explicit opt-in. Vicinae's browser
integration still requires installing its official browser extension in
Chrome/Brave/Firefox.

## Handy (local speech-to-text)

`--full` installs Handy: on macOS the `handy` Homebrew cask (an existing manual
install is adopted, not replaced); on Fedora `bin/install-handy`, which installs
a pinned RPM after a sha256 check, plus `ydotool` and `wl-clipboard`. The RPM
is pinned because GitHub's `latest` is unauthenticated; release 0.10.3 carries
no OpenPGP signature, so update the version and hashes in the script by hand.
Handy's own settings, history, recordings and models are never linked into this
repository.

On Fedora, `.config/handy/linux-settings.json` (Dutch, toggle mode, Shift+Insert
paste, no post-processing) is merged into Handy's settings store once Handy has
created it. Select Whisper Turbo or Medium in Handy first, download it, quit
Handy and rerun the installer. `--enable-handy-gnome` additionally gives your
user the `ydotoold` socket through a systemd drop-in (no `input` group) and
binds Ctrl+Alt+Space to `handy --toggle-transcription`.

## Vim and Neovim

Vim is the minimal editor for servers: one `.vimrc`, no plugins. Neovim
(`.config/nvim/init.lua`, `--full` only) is the IDE. It uses the built-in
`vim.pack` with gruvbox.nvim, nvim-treesitter, fzf-lua, which-key, nvim-tree,
nvim-web-devicons, gitsigns and lualine. Tree-sitter parsers are compiled on
first start with `tree-sitter-cli` and a C compiler. File and folder icons
follow VS Code's Gruvbox Material Icon Theme, drawn with Ghostty's built-in
Nerd Font symbols; icons the font lacks get a close substitute.

Press `Space` and wait for the menu, or `Space h` for this configuration's
shortcuts (with a link to every mapping).

| Key | Action |
| --- | --- |
| `Space ff`, `Ctrl-p` | files in the Git repository, with preview |
| `Space fp` | repositories under `~/git` (as tmux `prefix + f`), then its files |
| `Space fg`, `Space fw` | grep the repository, grep the word under the cursor |
| `Space fb`, `Space fr` | open buffers, recent files |
| `Space e`, `-` | to the file tree (`Space e` again closes it), current file in the tree; inside: `f` finds, `Tab` previews, `g?` help |
| `]h`, `[h`, `Space gp` | next/previous change, preview it (`Space gr` undoes it) |
| `Space gd`, `Space gD` | `git diff HEAD` of the current file or the whole repository (`q` goes back) |
| `Space gs` | changed files, with their diff as preview |
| `Space gb` | blame the current line |
| `Space \|`, `Space -`, `Space x` | split right, split below, close split |
| `Ctrl-h/j/k/l` | move between splits |

Update plugins with `:lua vim.pack.update()` and commit
`.config/nvim/nvim-pack-lock.json`. After an update of the VS Code icon theme,
regenerate `lua/vscode_icons.lua` as described in
`.config/nvim/scripts/vscode-icons.py`.

## Theme

Everything uses Gruvbox Dark Hard, preferring each tool's bundled theme:

- Ghostty: `theme = Gruvbox Dark Hard`; the Bash prompt uses its ANSI colors.
- bat: bundled `gruvbox-dark`; Vim: bundled `retrobox` on Vim 9 and newer.
- Neovim: gruvbox.nvim with `contrast = 'hard'`.
- Vicinae: bundled `gruvbox-dark`; VS Code: the `Gruvbox Dark Hard` extension.
- tmux and fzf: Gruvbox hex colors in `.tmux.d/theme.conf` and
  `.config/fzf/fzfrc`.
- K9s: `.config/k9s/skins/gruvbox-dark-hard.yaml`, with dark text on highlighted
  rows and K9s status colors.
- OpenCode: `.config/opencode/themes/gruvbox-hard.json`, the built-in `gruvbox`
  theme with the hard background. Select it with `"theme": {"name":
  "gruvbox-hard"}` in `~/.config/opencode/cli.json`, then restart OpenCode;
  theme files are only read at startup.
- Git: bright red and green for diffs and status; the normal Gruvbox red and
  green are too dark on the hard background.
- Obsidian: the Minimal theme with its Gruvbox color scheme and a CSS snippet;
  see [obsidian/README.md](obsidian/README.md).
