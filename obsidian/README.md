# Obsidian

Obsidian keeps its settings inside each vault (`<vault>/.obsidian/`), so the
installer does not touch it. The look: Obsidian's Minimal theme with its
Gruvbox dark color scheme, plus `gruvbox-hard.css` for the same hard
background (`#1d2021`) as the terminal and VS Code and the prompt's aqua
(`#8ec07c`) as accent. Minimal's Gruvbox only colors the accent, unlike the
community Gruvbox theme.

## Setup

1. Settings → Appearance → Themes → Manage: install and use **Minimal**.
2. Settings → Community plugins → Browse: install and enable
   **Minimal Theme Settings** (by kepano).
3. Settings → Minimal Theme Settings: set the dark mode color scheme to
   **Gruvbox**.
4. Link the snippet into the vault and enable it under Settings → Appearance →
   CSS snippets (press the reload icon first):

   ```bash
   mkdir -p <vault>/.obsidian/snippets
   ln -s ~/git/personal/.dotfiles/obsidian/gruvbox-hard.css <vault>/.obsidian/snippets/
   ```

   If the vault syncs through a service that does not follow symlinks, copy
   the file instead.
