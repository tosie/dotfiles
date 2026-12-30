# dotfiles

Fish, Starship, and Neovim, installed with [mise bootstrap](https://mise.jdx.dev/bootstrap.html). The same repo is the setup for macOS, Linux (headless or Hyprland), and Windows.

## Install

Install [mise](https://mise.jdx.dev/installing-mise.html), clone this repo, then from the repo root:

```sh
mise trust
mise bootstrap --dry-run
mise bootstrap
```

`mise bootstrap` is the same command on every machine. When the `Hyprland` binary is installed, the Ghostty config gains `async-backend = epoll`. After you install Hyprland later, run `mise bootstrap` again. This repo does not install a desktop.

`mise bootstrap` finishes with a final hook that sets fish as the login shell on macOS and Linux. It adds that fish binary to `/etc/shells` when it is missing, then runs `chsh`. Both steps can ask for your password. When fish is already the login shell, the hook does nothing. On Windows it reminds you to set the Windows Terminal profile. A dry run prints the hook and does not run it. `mise bootstrap remote` does not target native Windows SSH, so run bootstrap on the machine itself.

On macOS, the post-defaults hook unhides `~/Library` only while that folder is hidden. It writes the Firefox enterprise policy keys only when those keys are not set yet, and leaves an existing value alone.

Fish is not in winget. On Windows, install fish from [fishshell.com](https://fishshell.com/) before the fish config is useful. The other Windows tools come from winget.

## Update

Run `dot` on a machine that already has this repo. It fast-forwards `main`, runs `mise bootstrap`, and upgrades the tools in `[tools]` to the current latest. `mise.toml` keeps `latest`. A global `@latest` default follows that upgrade, so a login outside this repo picks up the new versions. The checkout has to be on `main`, with an upstream, and with no tracked changes. Open a new terminal, or run `reload`, to pick up fish changes.

`dot --dry-run` fetches, prints the commits a pull would add, and prints the bootstrap and upgrade plans.

When the history of `origin/main` was rewritten with a force-push, `main` cannot fast-forward. `dot` then lists any local commits that were never pushed and asks whether to hard reset `main` to the upstream. It only asks in a terminal, and `dot --dry-run` only reports the rewrite. When `main` and its upstream have split for any other reason, `dot` stops.

The first time `bin/dot` is in the repo, run `bin/dot` from the clone. That links `~/.local/bin/dot`. After that, `dot` is on `PATH`.

## Layout

`mise.toml` is the installer. It declares packages, links, the Hyprland Ghostty template, macOS defaults, and the bootstrap hooks.

| Path | Lands on |
| --- | --- |
| `config/fish/` | `~/.config/fish/` (`conf.d`, `functions`, and `completions` are linked file by file, so a local file next to them is left alone) |
| `config/starship.toml` | `~/.config/starship.toml` |
| `config/atuin/config.toml` | `~/.config/atuin/config.toml` |
| `config/ghostty/` | `~/.config/ghostty/` on macOS and Linux |
| `config/fastfetch/` | `~/.config/fastfetch/` |
| `config/tmux/tmux.conf`, `base.conf` | `~/.config/tmux/` |
| `config/git/` | `~/.config/git/` |
| `config/nvim/` | `~/.config/nvim` |
| `config/ruby/gemrc`, `irbrc` | `~/.gemrc`, `~/.irbrc` |
| `bin/it2*`, `imgcat`, `imgls`, `rmate` | `~/.local/bin` |
| `bin/pbcopy` | `~/.local/bin` on Linux and Windows |

`config/fish/config.fish` contains `mise activate fish | source`. Do not also set `[bootstrap.mise_shell_activate]` for fish. Mise skips that generated block when this file already owns the path.

An old `~/.gitconfig`, `~/.zshrc`, `~/.zprofile`, `~/.p10k.zsh`, `~/.vimrc`, `~/.tmux.conf`, `~/.gitignore`, or `~/.localrc` is removed on bootstrap so it does not shadow the new files.

## Tools

Mise tools: atuin, difftastic, fastfetch, flyctl, glow, lazygit, neovim, starship, tmux, and usage come from the mise registry. Git Credential Manager comes from its GitHub releases as `github:git-ecosystem/git-credential-manager`. tmux is Linux and macOS only. The others install on macOS, Linux, and Windows. Each is `latest` in this repo. After install, bootstrap sets a global `@latest` default when that tool has none, so the shims work from `$HOME` (an SSH login) as well as inside this repo. An existing global version is left alone.

The rest are system packages, with Homebrew on macOS, apt or pacman on Linux, and winget on Windows, where that package exists. Apt names match Debian. An older Ubuntu release may not ship every one of them yet.

System packages: fish (not winget), git, btop, and watch (Homebrew and apt). Unix only: nnn, ncdu, and lnav.

macOS only: Homebrew `shellenv` with analytics off, Kaleidoscope and difftastic in the macOS git include, Postgres.app on `PATH` when that app is installed, and the macOS defaults from the old `macos/set-defaults.sh`.

Windows does not get iTerm, Postgres.app, Kaleidoscope, or Homebrew. The iTerm helper scripts are still installed.

## Shell

Fish is the interactive shell. Starship is the prompt (the same `starship.toml` Omarchy uses). Over SSH it starts with `user@host`. A local login keeps the directory, git state, and `❯`. The username still appears, with a trailing `@`, for root and when this shell's user is not the login user. Ctrl-R is Atuin: it cycles session, directory, then global. Enter runs the line. Tab edits it. Up and Down stay fish prefix search.

Atuin starts offline. To sync later, run `atuin register` for the hosted service, or set `sync_address` in `~/.config/atuin/config.toml` for a server you run. Leave it unset to stay local. The encryption key (`~/.local/share/atuin/key`) and the session token stay on the machine. Import existing history once, yourself, with `atuin import auto`.

`reload` sources `conf.d`, `config.fish`, functions, and completions again in this shell. `c` with no argument opens `~/Developer`. With a path it opens that project, so `c some/project` is `~/Developer/some/project`. On a machine with no `~/Developer`, `c` uses `~/Projects` instead. Tab completes directories under that folder, one component at a time and ignoring case, so `c so` becomes `c some/` and `c some/pro` becomes `c some/project/`. The completed path uses each directory's real name. `tm` attaches the tmux session named `main`. `n` opens Neovim, and opens the current directory when called with no arguments. Docker keeps `d`, `d-c`, `dcd`, `dcu`, and `dcud`. Ruby keeps `be` and `ber`. OpenCode keeps `oc` and `ocm`.

An alias is a fish function, stored in one of two places. A single alias can have its own file in `config/fish/functions/`, named after the function, which fish loads on first use. Aliases grouped by tool share a file in `config/fish/conf.d/` (`docker.fish`, `ruby.fish`, `opencode.fish`), which fish sources at startup. A file in `functions/` whose name differs from its function is not loaded in a fresh shell.

## Git

The alias list, the macOS, Linux, and Windows includes, and rerere stay. The default branch is `main`. Copy `config/git/local.example` to `~/.config/git/local` and put your name and email there. That file is gitignored. `git` is the real git binary.

On Omarchy, `config/git/config-omarchy.tera` is rendered to `~/.config/git/config-omarchy` and included after the Linux file. It makes git sign in to GitHub over HTTPS with the GitHub CLI login, which is what `gh auth setup-git` sets up. The render runs `command -v omarchy` and `command -v gh`. When either is absent the file is empty. Do not run `gh auth setup-git` itself: it writes the same lines into `config/git/config`, where they would apply on every machine.

## Editor

Neovim uses the LazyVim starter plus the Omarchy overlay in `config/nvim`. The first `nvim` launch installs plugins. `Space` is the leader key. `EDITOR` is `nvim`.

On Omarchy, `theme.lua` loads `~/.local/state/omarchy/current/theme/neovim.lua` when Quattro has written it, and reloads that file when Omarchy emits `LazyReload`. On every other machine the colorscheme is tokyonight.

## iTerm

`imgcat`, `imgls`, `it2*`, and `rmate` are on `PATH` everywhere. The image and `it2*` scripts print iTerm escape sequences, so they display when you SSH in from iTerm on macOS. `rmate` opens a file in an rmate listener on the machine you SSH from. `pbcopy` is the same clipboard script as `it2copy` and is installed on Linux and Windows. On macOS the system `pbcopy` stays on `PATH`. On Windows, fish runs these scripts with `bash.exe` from Git for Windows. The iTerm app itself is not installed on Linux or Windows. Fish also loads iTerm's shell integration so prompt marks work over that SSH session.

## Ghostty and Hyprland

Install Ghostty yourself. Bootstrap links its config, which uses Gruvbox, Berkeley Mono at 14pt, and the key bindings Omarchy ships: Shift+Enter and Alt+Shift+Enter are sent as CSI-u, so Claude Code and tmux can tell them from Enter, and Super+Ctrl+Shift+Alt with an arrow key resizes a split. `config/ghostty/config.d/hyprland.tera` is rendered to `~/.config/ghostty/config.d/hyprland`. The render runs `command -v Hyprland`. When that binary is present the file contains `async-backend = epoll`. When it is absent the file is empty.

On Omarchy, `config/ghostty/config.d/omarchy.tera` is rendered to `~/.config/ghostty/config.d/omarchy` and loaded after the shared config. It holds Omarchy's Ghostty defaults: colors from the current Omarchy theme, the Omarchy font at 9pt, window padding, and a slower mouse scroll. The font is read with `omarchy font current` when the file is rendered, so run `mise dotfiles apply` after `omarchy font set`. On every other machine the file is empty.

## tmux

tmux works the way it does on Omarchy, on every machine. `tmux.conf` loads the config Omarchy ships (`/usr/share/omarchy/config/tmux/tmux.conf`) when that file exists, and `base.conf` everywhere else. `base.conf` is a copy of that Omarchy file, apart from the prefix `?` key, which stays tmux's built-in key list. Update the copy when Omarchy changes its config. Put settings for every machine in `tmux.conf` below the block that picks the file.

The prefix is Ctrl-Space, and Ctrl-b still works. In copy mode `v` starts a selection and `y` copies it. The copy reaches the system clipboard through the terminal (OSC 52), not through `pbcopy`. iTerm only accepts it when "Applications in terminal may access clipboard" is on in its settings.
