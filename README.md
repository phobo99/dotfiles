# Pholuu macOS Dotfiles

Repository: personal macOS setup for frontend, React Native, Expo, and terminal AI agents.

This repository keeps a new Mac close to daily-driver ready without tracking local app state, browser profiles, credentials, session history, or generated caches.

---

## The Problem

Fresh macOS setup gets messy quickly:

- Terminal, editor, browser, mobile, and AI-agent settings live in different places.
- Browser profiles, app sessions, SQLite state, and auth files are easy to commit by accident.
- React Native and Expo need several moving parts: Java, Android tooling, CocoaPods, Watchman, Docker/Colima, and Node tooling.
- Rebuilding a machine later is hard if the setup notes are only memory.

Traditional dotfiles help with shell config, but they usually do not document what is intentionally not portable.

## The Solution

This repo uses a small `bootstrap.sh` plus GNU Stow:

- Installs Homebrew packages from `Brewfile`.
- Disables Homebrew analytics.
- Installs Oh My Zsh, autosuggestions, and syntax highlighting; prompt is Starship.
- Stows selected config directories into `$HOME`.
- Installs VS Code and Cursor extensions from tracked lists.
- Installs mise-managed runtimes and global JS tooling from `mise/.config/mise/config.toml`: Node 24.22.1, Bun 1.4.3, `pnpm` 10.19.0, Yarn 4.6.0, `eas-cli` 25, Claude Code, `agent-react-devtools`, and the `pi` coding agent (1.5.2).
- Installs Vite+ (`vp`) 1.9.0 for builds only, with `vp env off` so it never manages Node or package managers.
- Keeps non-TTY shells quiet so scripts and agents do not load prompt/plugin UI.
- Keeps secrets, auth state, browser profiles, telemetry, logs, caches, and SQLite databases out of Git.

## What It Installs

Core CLI:

- `git`, `stow`, `ripgrep`, `eza`, `fzf`, `zoxide`, `starship`, `fd`, `bat`
- `mise`, `direnv`, `watchman`, `cocoapods`, `rbenv`
- `docker`, `docker-compose`, `colima`
- `gh`, `gitleaks`, `scrcpy`, `rtk`, `emojify`
- mise-managed Node 24.22.1, Bun 1.4.3, `pnpm` 10.19.0, Yarn 4.6.0, `eas-cli` 25, Claude Code, `agent-react-devtools`, and the `pi` coding agent (1.5.2)
- Vite+ `vp` (official installer, build toolchain only)

Applications:

- Development: VS Code, Cursor, Android Studio, Android Platform Tools, Zulu JDK 17
- Terminal and agents: Ghostty, Codex, CodexBar
- Browsers: Chrome, Brave, Zen
- Network/debugging: Proxyman, Cloudflare WARP, ngrok
- Expo: Expo Orbit
- Communication/productivity: Slack, Telegram, Raycast

## Architecture

### Directory Structure

```text
dotfiles/
|-- bootstrap.sh                         # Main setup script
|-- Brewfile                             # Homebrew formulae and casks
|-- .gitignore                           # Secret, auth, cache, and generated-state ignores
|-- agents/
|   `-- sync-skills.sh                   # Link skills from github.com/phobo99/skills
|-- CHANGELOG.md                         # Dated record of what changed and why
|-- scripts/
|   |-- check-drift.sh                   # Read-only machine vs repo report (bootstrap.sh --check)
|   |-- check-secrets.sh                 # Fast pre-push secret pattern scan
|   |-- check-dev-env.sh                 # React Native/Expo/Next.js environment check
|   `-- install-editor-extensions.sh     # VS Code and Cursor extension restore
|-- docs/
|   |-- inventory.md                     # Current machine inventory snapshot
|   |-- development-environment.md       # Expo/RN/Next.js toolchain notes
|   |-- manual-app-state.md              # State intentionally restored by login/manual sync
|   |-- optimization-audit.md            # Shell/app-state optimization notes
|   `-- security-audit.md                # Current machine security review
|-- mise/
|   `-- .config/mise/config.toml         # Global mise toolchain
|-- zsh/
|   |-- .zshenv
|   |-- .zprofile
|   `-- .zshrc
|-- starship/
|   `-- .config/starship.toml
|-- git/
|   `-- .gitconfig
|-- ghostty/
|   `-- Library/Application Support/com.mitchellh.ghostty/config.ghostty
|-- vscode/
|   `-- Library/Application Support/Code/User/settings.json
|-- cursor/
|   `-- Library/Application Support/Cursor/User/
|-- codex/
|   `-- .codex/
|-- claude/
|   `-- .claude/
`-- opencode/
    `-- .config/opencode/
```

### Key Design Decisions

1. Use Stow instead of copying files

GNU Stow creates symlinks from this repo into `$HOME`, so the repository remains the source of truth.

```sh
stow --target "$HOME" --no-folding zsh git ghostty vscode cursor codex claude opencode starship mise
```

`bootstrap.sh` backs up any real (non-symlink) file in the way, e.g. `~/.zshrc` becomes `~/.zshrc.bak-<timestamp>` before it is linked.

2. Do not track local app state

Browser profiles, cookies, extension state, certificates, VPN state, telemetry, sessions, logs, and SQLite databases are machine-local. They are ignored and documented in `docs/manual-app-state.md`.

3. Keep non-interactive shells quiet

The zsh config guards prompt and plugin loading so script and agent shells stay fast and predictable.

4. Use mise for runtimes and global JS tooling

mise (installed by Homebrew) owns Node, Bun, pnpm, Yarn, and global npm CLIs. The global pins live in `mise/.config/mise/config.toml` and are meant to be stowed to `~/.config/mise/config.toml`; bootstrap runs `mise install` from it. On this machine the live file is currently a regular file, not the Stow symlink, so `mise use -g` edits the live copy only — copy those pins back into this repo (re-stow later if you want the symlink restored). `~/.zshrc` runs `eval "$(mise activate zsh)"` after `. "$HOME/.vite-plus/env"` so mise's Node wins, and `~/.zprofile` loads `mise activate zsh --shims` for login shells that skip `.zshrc` (IDEs, GUI apps, scripts).

Per-project versions:

```sh
cd my-project
mise use node@24.19.0 pnpm@11.5.0   # writes mise.toml (commit it)
mise install                        # installs what the current directory's config needs
```

Use `mise.local.toml` for personal, uncommitted overrides. `mise install` only installs tools for configs that apply to the current directory (plus the global config).

Update a global tool: `mise use -g npm:eas-cli@25`, then copy the change back into this repo. That copy-back is required while `~/.config/mise/config.toml` is a regular file rather than the Stow symlink.

Vite+ is used only as the build toolchain (`vp build`, `vp check`, `vp test`). Bootstrap installs it with `curl -fsSL https://vite.plus | VP_VERSION=1.9.0 bash` and runs `vp env off`. Use `vp upgrade` to update it and `vp migrate` per repo.

Claude Code note: when installed as `npm:@anthropic-ai/claude-code` under mise its native binary may be missing; bootstrap runs the package's `install.cjs` with `node` if `claude --version` fails.

5. Treat agent configs as sensitive operational config

Codex, Claude, and opencode configs are portable, but their auth/session files are not. Permission-heavy agent settings should be reviewed after every new-machine restore.

## Agent Skills

Personal agent skills live in a sibling repository,
**[phobo99/skills](https://github.com/phobo99/skills)**, not in this repo.
This repo only owns the script that installs them:

```sh
./agents/sync-skills.sh            # clone or fast-forward, then link every skill
./agents/sync-skills.sh --status   # show where each skill link points
./agents/sync-skills.sh --unlink   # remove only the links this script created
```

- The skills repo is cloned to `~/.local/share/agent-skills` and kept in sync
  with `git pull --ff-only` (a dirty checkout is refused, never overwritten).
- Each skill gets one symlink in `~/.agents/skills` (Codex, OpenCode, Pi,
  Cursor) and one in `~/.claude/skills` (Claude Code; respects
  `CLAUDE_CONFIG_DIR`).
- Existing directories and links the script did not create are reported and
  left alone. Links to skills deleted upstream are removed on the next sync.
- Edit skill content in the skills repo, push it, then run the sync on each
  machine. `bootstrap.sh` runs the sync at the end; a failure there only
  prints a warning.

## Usage

### Quick Start

```sh
git clone https://github.com/phobo99/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh            # new Mac only
```

`bootstrap.sh` is for a **new** Mac. On a Mac that is already provisioned it
refuses to run, so a daily-driver machine (which may have more than the repo)
is never reset by accident:

| Command | Use |
|---|---|
| `./bootstrap.sh` | First-time setup. Writes `~/.config/dotfiles/provisioned` when done. |
| `./bootstrap.sh --check` | Read-only drift report (`scripts/check-drift.sh`). Safe on any machine. |
| `./bootstrap.sh --force` | Deliberate full re-run on a provisioned Mac. Backs up conflicting files; `brew bundle --no-upgrade`. |

On the main Mac, fix drift one item at a time instead (`brew install <name>`,
`stow --target "$HOME" --no-folding <package>`, `mise install`) and record it
in [CHANGELOG.md](CHANGELOG.md). The [`dotfiles-keeper`](https://github.com/phobo99/skills/tree/main/dotfiles-keeper)
agent skill does exactly that.

The script will:

1. Install Homebrew packages and casks from `Brewfile`.
2. Install or update Oh My Zsh and zsh plugins (prompt is Starship, installed via Homebrew).
3. Stow tracked config directories into `$HOME`.
4. Restore VS Code and Cursor extensions.
5. Install mise-managed Node, Bun, package managers, Expo, and agent tooling (`mise install`).
6. Install Vite+ for builds and run `vp env off`.
7. Write the provisioned marker, then link personal agent skills from [phobo99/skills](https://github.com/phobo99/skills) (`agents/sync-skills.sh`).

After install, check the development toolchain:

```sh
./scripts/check-dev-env.sh
```

### Daily Usage

After installing or changing something on this Mac, or editing setup files:

```sh
./bootstrap.sh --check          # what differs between this Mac and the repo
# capture machine changes into Brewfile / mise / editors / stow packages,
# or apply repo changes one item at a time
./scripts/check-dev-env.sh
```

Every change to the repo gets a line in [CHANGELOG.md](CHANGELOG.md) under
today's date: what changed and why.

Before committing or pushing:

```sh
./scripts/check-secrets.sh
git diff --check
git status --short
```

For project-local environment variables, create a project `.envrc` and allow it once:

```sh
cp .envrc.example .envrc
direnv allow
```

Keep real secrets in `.env`, `.env.local`, password managers, or provider dashboards. Do not commit `.envrc` if it exports secret values.

For Expo projects:

```sh
eas login
eas whoami
npx expo install expo-dev-client
eas build:configure
```

For Next.js projects on Vercel (optional; Vercel CLI is not installed globally):

```sh
npx vercel login
npx vercel link
npx vercel env pull .env.local
pnpm dev
```

### Before Pushing

Run:

```sh
./scripts/check-secrets.sh
git status --ignored
```

The secret scan uses both a lightweight `rg` pattern check and `gitleaks` when available. It catches common mistakes, but it does not replace reviewing staged diffs.

### Update Inventory

When the machine changes meaningfully, update:

- `Brewfile` for installable packages.
- `mise/.config/mise/config.toml` for global runtimes and JS CLIs.
- `docs/inventory.md` for observed local apps, launch agents, and tool versions.
- `docs/development-environment.md` for Expo, React Native, and Next.js setup decisions.
- `docs/manual-app-state.md` for anything restored by login or manual app setup.
- `docs/security-audit.md` after checking system security state.

## Security Checklist

Current security audit: `docs/security-audit.md`.

High-priority items to review on this machine:

- Enable macOS Application Firewall and stealth mode.
- Install the available macOS Tahoe 26.5.2 update.
- Re-enable automatic macOS download/install, critical updates, and config data updates if you want the safer default.
- Re-authenticate GitHub CLI; the current `gh` token is invalid.
- Consider replacing the existing RSA SSH key with Ed25519.
- Review Claude `skipDangerousModePermissionPrompt: true` before using untrusted prompts or repos.
- Review Codex MCP servers and trusted paths after every restore.

Useful checks:

```sh
./scripts/check-secrets.sh
spctl --status
csrutil status
/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
/usr/libexec/ApplicationFirewall/socketfilterfw --getstealthmode
softwareupdate --list
gh auth status
```

## Recovery Notes

On a replacement Mac:

```sh
git clone <your-repo-url> ~/dotfiles
cd ~/dotfiles
./bootstrap.sh
```

Then restore manual app state:

- Sign in to browsers and sync profiles intentionally.
- Sign in to Slack and Telegram.
- Re-register Cloudflare WARP.
- Reinstall/retrust Proxyman certificates only when needed.
- Re-authenticate GitHub CLI.
- Recreate any SSH/GPG keys that should be unique to the machine.

Do not commit restored browser profiles, VPN state, certificates, auth files, session history, caches, logs, or local databases.
