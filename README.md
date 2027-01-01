# dotfiles

My macOS setup, managed with [chezmoi](https://www.chezmoi.io/): shell, git,
keyboard remapping, Claude Code, and app settings. I use this primarily for
syncing configurations across machines (e.g., app settings, shell config), but
it also serves to streamline the setup of new machines.

## Setup

All it takes is one command, which can be run on an existing computer or a
brand new Mac with nothing installed:

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply --use-builtin-git=true \
  --source="$HOME/Developer/dotfiles" jacksluong/dotfiles
```

chezmoi installs itself, clones this repo to `~/Developer/dotfiles`, asks a
few setup questions, then applies it. This will:

- Set up SSH keys for GitHub
- Install Homebrew, its packages, and Mac apps
- Create and populate `~/Developer`
- Install remaining tools (e.g., Claude Code, pnpm, Node.js, Barnata, Bouncer)
- Write every managed file
- Set up symlinks for personal AI skills repo
- Set up keyboard remapping (kanata and Barnata)
- Set the Dock's pinned items
- Open every installed app once
- Install my Raycast extensions

### Setup questions

| Question | Asked when |
|---|---|
| Will this machine also be used for work? [y/n] | always |
| App bundles to install: personal, work (each listing its apps) | machine is also for work |
| Work GitHub email, blank if the personal GitHub is used for work | machine is also for work |
| Which identity is the default for Git and GitHub: personal or work? | work email given |
| Work GitHub org, blank if work repos are on a host other than github.com | personal is the default |

A personal-only machine installs the personal bundle and skips all work
setup. Leaving the work email blank skips the work Git and SSH setup.

## Overview

### Shell

zsh with [oh-my-posh](https://ohmyposh.dev) (for that sweet prompt customization),
[autosuggestions](https://github.com/zsh-users/zsh-autosuggestions), and [syntax
highlighting](https://github.com/zsh-users/zsh-syntax-highlighting). `~/.zshrc`
also wires up pyenv, pnpm, gcloud, fzf for history search, and all of my custom shell
functions, which are described below.

| File | What it adds |
|---|---|
| `git.sh` | `commit`, `push`, `switch`, `clone`, `merge`, `stash` and friends, wrapping git with prompts and safe defaults |
| `aliases.sh` | `g` for `git`, `sw` for git switching, `cl` for claude, `rm` via `trash`, a `cd` that navigates interactively when called with no arguments, etc. |
| `icd.sh` | the interactive `cd` picker (see [gist](https://gist.github.com/jacksluong/744ee3e30f6fc05a5563353e6db28aca)) |
| `zedkill.sh` | `zedkill`, a picker for killing processes that AI agents in Zed left running |
| `helpers.sh` | shared prompt/validation helpers used by the others |

Machine-specific config that shouldn't be synced goes in `~/.zshrc.local`,
which `.zshrc` sources if present. It stays untracked.

### Git and SSH

`~/.config/git/config` is templated per machine. Commits use the default
identity's email. With a work email, the other identity's email applies to:

- work default: repos under my personal GitHub user
- personal default, with a work org: repos under that org
- personal default, no work org: repos with a remote outside github.com

SSH keys are generated on first apply and added to GitHub via `gh`.
`~/.ssh/config` is templated to match.

Git rewrites `https://github.com/` URLs to SSH for clones, fetches, pulls,
and pushes, including existing remotes. Personal and work repos use their
configured SSH keys. The SSH bootstrap also sets `gh` to use SSH for GitHub
Git operations, including when `gh` is already logged in.

Run `chezmoi apply` after pulling these changes on an existing machine.
The initial chezmoi download and bootstrap clone still use HTTPS.

### Repos

With the personal bundle, my repos are cloned into `~/Developer`. This directory
is where I keep all of my active personal projects and code.

### Keyboard

[kanata](https://github.com/jtroo/kanata) remaps the built-in MacBook
keyboard to a Canary layout with home-row mods and multiple layers using
[my config](https://github.com/jacksluong/dotfiles/blob/main/home/dot_config/kanata/kanata.kbd),
which has full parity with [my split keyboard layout](https://configure.zsa.io/voyager/layouts/JRoWm/latest/0)
for my Voyager).

To enable easier kanata management via a menu bar icon, I use [Barnata](https://github.com/jacksluong/barnata),
an app I created. The config is tracked by chezmoi.

### Memory limit

`~/.local/bin/limit-memory` runs a command and ends it if it uses too much
memory, GPU memory included. The global agent instructions tell agents to run
heavy commands through it.

```sh
limit-memory --gb 12 --seconds 600 <command>
```

### Claude Code

Multiple files are written to `~/.claude/`:

- `CLAUDE.md` - global instructions applied in every project
- `settings.json` - model, effort, theme, output style, Code Mode, and status line wiring
- `output-styles/custom-concise.md` - the custom output style for Claude Code
- `statusline-command.sh` - custom status line showing model, context use,
  rate limits, and diff size

### Codex

On work machines, the Codex CLI is installed with its standalone installer.

`~/.codex/AGENTS.md` holds the global instructions for Codex. It is a template
that combines the Claude Code `CLAUDE.md` and `custom-concise` output style.

chezmoi sets `model_context_window = 1000000` in `~/.codex/config.toml`.
Codex caps the usable window for the active model. Zed defaults to GPT-6.2 Sol.

### AI skills

Personal agent skills live in their own repo,
[jacksluong/skills](https://github.com/jacksluong/skills). It is declared as a
chezmoi external, so chezmoi clones it itself and pulls it whenever chezmoi is
applied.

Symlinks are created for each `skills/<name>/` from the clone into the
directories the harnesses read:

- `~/.claude/skills` for Claude Code
- `~/.agents/skills` for Codex

When a skill is edited in `~/Developer/skills`, the change is live in the next
agent session. I also have the [Playwright CLI](https://playwright.dev/) skill
installed globally, but it is installed via script and not tracked by
`chezmoi`.

### Raycast extensions

My Raycast extensions live in their own repo,
[jacksluong/raycast-extensions](https://github.com/jacksluong/raycast-extensions).
Like the skills repo, it is a chezmoi external, so chezmoi clones it to
`~/Developer/raycast-extensions` and pulls it whenever chezmoi is applied.

After each apply, a setup script runs the repo's `install.sh` for every
extension that Raycast doesn't have yet. Widgets and menu bar commands still
need to be added in Raycast by hand. To reinstall an extension after it
changes, run `./install.sh <folder>` in the repo.

### Bouncer

To limit my time on sites like Reddit and YouTube, I use
[Bouncer](https://github.com/jacksluong/bouncer), a Safari extension I
created. It still needs to be turned on in Safari by hand.

### Editor

The settings and keybindings for my code editor, [Zed](https://zed.dev), are
also synced via `chezmoi`.

- `settings.json` - theme, fonts, agent panel, git, and terminal settings
- `keymap.json` - custom bindings on top of the VSCode base keymap

Zed rewrites both files when settings change in the UI, so `chezmoi re-add`
pulls those changes back into the repo.

### Homebrew

`Brewfile` installs on every machine CLI tools (`git`, `bat`, `fzf`, `gh`,
`pyenv`, `kanata`, `chezmoi`, etc.), zsh plugins, a few apps (AutoPiP,
Raycast, Claude, Craft), and the Fira Code Nerd Font (gotta love ligatures!).

The app bundles chosen during setup add more:

- `Brewfile.personal` - iTerm2, Zed, Steam, Spark, CleanShot, Xcode,
  iWork apps, and Safari extensions (uBlock Origin Lite, TabBack, Capital One
  Shopping)
- `Brewfile.work` - Slack, Postman

Mac App Store apps are installed by `brew bundle` through
[mas](https://github.com/mas-cli/mas).

### Configs and app settings

Some apps have no non-interactive import, so their settings exports live in
`imports/` and are applied by hand:

- `imports/iterm/keybindings.itermkeymap` and `imports/iterm/profiles.json` -
  iTerm2 key bindings and profiles
- `imports/raycast/raycast.rayconfig` - Raycast settings, via Raycast >
  Settings > Advanced > Import Settings

`imports/macos/symbolichotkeys.plist` (System Settings > Keyboard > Keyboard
Shortcuts bindings) is imported by a setup script, but the App Shortcuts tab
within that needs me to put in the shortcuts.

The Dock's pinned items and their order are set once per machine by a setup
script using [dockutil](https://github.com/kcrawford/dockutil).

Also managed are `~/.vimrc` (bootstraps vim-plug), `~/.config/git/ignore`,
`~/.hushlogin`, and the oh-my-posh theme.

## Making changes

```sh
chezmoi diff     # preview
chezmoi apply    # sync repo to $HOME
chezmoi re-add   # pull edits made in $HOME back into the repo
chezmoi update   # pull this repo and its external repos, then apply
```

Edit files in this repo, or edit the deployed file and re-add it. Setup
scripts are idempotent.

A post-commit hook in `.githooks/` applies the files changed by each commit. It
skips files with conflicts and lists them to apply by hand.

## How it works

Each `chezmoi apply` then goes through three phases:

1. **`before` scripts.** These scripts live in `home/.chezmoiscripts/` and run
   before the apply itself, in alphabetical order. In this repo, they install
   Homebrew, install the latest Python with pyenv, set up tools that ship their
   own installer (e.g., Claude Code, pnpm, Node.js, playwright-cli, cf, gcloud, Barnata, Bouncer), set up SSH
   keys, and do other things.
2. **The apply.** I have chezmoi track external git repos for my AI skills
   and Raycast extensions, so those get cloned. Then, every managed file is
   rendered and written to its place in `$HOME`. This includes all the files
   related to shell setup, app config (Zed, Claude Code, etc.), and more.
3. **`after` scripts.** More scripts that live in `home/.chezmoiscripts/` but
   run after the apply. Their actions include but are not limited to: install
   vim plugins, clone my repos, set up my keyboard as described above, open
   every installed app, and install my Raycast extensions.

> Note: `home/` is the source directory for `$HOME`, which determines where
  files are written. Nothing outside of `home/` is managed by chezmoi.

There are chezmoi prefixes that have special meanings, such as `private_` and
`dot_`. The name of a script in `home/.chezmoiscripts/` determines when it runs:

| Prefix | When it runs |
|---|---|
| `run_once_` | once per machine, tracked by the script's contents |
| `run_onchange_` | again whenever the script's contents change |
| `run_` | on every apply |

Generally, most of my chezmoi scripts are only involved in setting up a new
machine.
