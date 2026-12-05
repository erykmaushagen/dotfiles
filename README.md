# dotfiles

My macOS setup: zsh, git, Homebrew and system defaults, managed with an install script.

## Install

```sh
git clone https://github.com/erykmaushagen/dotfiles.git ~/GitHub/dotfiles
bash ~/GitHub/dotfiles/install.sh
```

Skip sections as needed:

```sh
bash install.sh --skip-brew    # skip Homebrew + brew bundle
bash install.sh --skip-vscode  # skip VS Code settings + extensions
bash install.sh --skip-macos   # skip macOS system defaults
```

## What's included

| File / folder | What it does |
|---|---|
| `Brewfile` | Homebrew formulae, casks, Mac App Store apps, VS Code extensions, npm globals |
| `zsh/.zshrc` | Shell config: conda, Java, Angular CLI, SDKMAN, sources `aliases.zsh` |
| `zsh/aliases.zsh` | Custom shell aliases (empty by default — add yours here) |
| `git/.gitconfig` | Username, email, `autocrlf = input`, `pull.rebase = true` |
| `vscode/settings.json` | Editor preferences, LaTeX recipes, C++ config, Copilot rules |
| `vscode/extensions.txt` | 38 extensions installed via `code --install-extension` |
| `macos/defaults.sh` | Dock autohide, faster key repeat, hidden files, file extensions, screenshot path |
| `scripts/folders.sh` | Creates `~/Projects`, `~/Uni/WS24_25…SS26`, `~/Pictures/Screenshots` |

Configs are symlinked (not copied), so edits in this repo take effect immediately.

## Customization

**Add a shell alias** — edit `zsh/aliases.zsh`.

**Add a Homebrew package** — add a line to `Brewfile`, then run `brew bundle`.  
To regenerate from what's currently installed: `brew bundle dump --force`.

**Add a VS Code extension** — append the extension ID to `vscode/extensions.txt`.  
To regenerate from what's currently installed: `code --list-extensions > vscode/extensions.txt`.

**Add a semester folder** — add a `make_dir` line to `scripts/folders.sh`.

**Add a macOS default** — add a `defaults write` line to `macos/defaults.sh`.

**Set `$DOTFILES`** — if the repo lives somewhere other than `~/GitHub/dotfiles`, export
`DOTFILES=/your/path` before running `install.sh`, or add it to your environment.
