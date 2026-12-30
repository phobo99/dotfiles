# Changelog

What changed in this setup and why, newest first. One dated section per day
of changes; group lines under **Added**, **Changed**, **Removed** or **Fixed**.
Git history has the diffs; this file has the intent.

Record machine-only decisions here too (things deliberately left out of the
repo), so a future restore does not wonder whether they were forgotten.

## 2026-12-29

### Changed
- Claude Code now comes from the Homebrew cask `claude-code@latest` instead of npm: one install instead of three (global npm in node 24.22.1 and 24.16.0, plus the mise pin 2.1.201), and the process is named `claude` instead of the npm package's `claude.exe`. Brewfile, README and docs updated.

### Removed
- `mise/.config/mise/config.toml`: the `npm:@anthropic-ai/claude-code` pin, replaced by the cask.
- `bootstrap.sh`: the `install.cjs` workaround for the npm build's missing native binary; the cask ships the binary itself.

## 2026-12-16

### Added
- `scripts/codex-config-clean.sh` + `.gitattributes`: a git clean filter that strips `[projects."<path>"]` and `[hooks.state."<path>"]` tables from `codex/.codex/config.toml`, so local paths stay out of this public repo while the live config keeps its trust entries. `bootstrap.sh` enables it per clone and `check-drift.sh` flags it when missing.

### Fixed
- `bootstrap.sh`: also set `filter.codex-config.smudge cat`; with `required true` and no smudge, git refused to check out `codex/.codex/config.toml`.

### Changed
- `~/.config/mise/config.toml` is now the Stow link to `mise/.config/mise/config.toml` (the old real file had the same pins; backed up as `config.toml.bak-<timestamp>`), so `mise use -g` changes show up in `git diff` without copying back. README, inventory and the config comment updated.
- `codex/.codex/config.toml`: capture the config Codex is using on this Mac (model `gpt-6.2-sol`, low reasoning effort, the slimmer argent rules and its newer tool approvals, the ponytail and Figma plugins); the previously tracked trusted-project paths are dropped by the new filter.

### Removed
- `claude/.claude/settings.json`: Superpowers Claude Code plugin (`superpowers@superpowers-marketplace`) and its marketplace `obra/superpowers-marketplace`; no longer used.

## 2026-12-15

### Added
- `git` (brew): a standalone git at `/opt/homebrew/bin/git`. The Apple `/usr/bin/git` is a shim into Xcode, which the `claude plugin eval` sandbox cannot read, so agent runs inside evals had no working git. Now first on PATH; `~/.gitconfig` and the `osxkeychain` credential helper work as before.

## 2026-12-14

### Added
- `agents/sync-skills.sh`: clone [phobo99/skills](https://github.com/phobo99/skills) to `~/.local/share/agent-skills` and link each skill into `~/.claude/skills` and `~/.agents/skills`; never replaces links it did not create.
- `scripts/check-drift.sh` and `./bootstrap.sh --check`: read-only report of how this Mac differs from the repo (Stow links, Brewfile, mise, editor extensions, uncommitted changes).
- `CHANGELOG.md` (this file), seeded from git history.

### Changed
- `bootstrap.sh` refuses to run on an already provisioned Mac (marker file at `~/.config/dotfiles/provisioned`, or `~/.zshrc` already linked into this repo). Use `--force` for a deliberate full re-run.
- `bootstrap.sh` runs `brew bundle --no-upgrade`, so a re-run installs missing packages without upgrading everything else.
- `bootstrap.sh` writes the provisioned marker after a successful run, and syncs agent skills at the end (a failure there only warns).
- `~/.claude/CLAUDE.md` on the main Mac is now the Stow link to `claude/.claude/CLAUDE.md` (the repo version, with the "Global agent guidance" section, is canonical).

## 2026-12-12

### Changed
- Turn on Claude Code's experimental Code Mode.

## 2026-12-03

### Changed
- Pin the official Vite+ installer to 1.9.0; Vite+ is the build toolchain only (`vp env off`).
- Sync the Mac's current toolchain into the repo (Brewfile, mise pins, inventory).

## 2026-10-16

### Changed
- Migrate Node tooling from Volta to mise (Node, Bun, pnpm, Yarn and global CLIs pinned in `mise/.config/mise/config.toml`).

## 2026-07-06

### Added
- fzf preview and Brewfile-managed VS Code extensions.
- opencode CLI.

### Changed
- Replace Powerlevel10k with Starship; custom OS icon, stash count, and status / command duration on line 1.
- Sync editor and tool config drift back into the repo.

### Fixed
- New-tab prompt confusion and PATH / plugin gaps in zsh.
- Missing Nerd Font glyphs, via a symbols fallback font.
- Volta / Homebrew PATH precedence.

## 2026-07-04

### Added
- Initial lean, reproducible macOS developer setup: Brewfile, GNU Stow packages, `bootstrap.sh`.
- Node toolchain, Claude Code, Android tooling for React Native / Expo.
- Ghostty (baseline terminal) with tracked settings, Raycast, daily browser and communication apps.
- VS Code and Cursor setup, with extension lists kept outside Stow packages.

### Changed
- Restore the full zsh prompt stack; handle an existing Oh My Zsh directory during bootstrap.
