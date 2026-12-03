# Machine Inventory

Updated on 2026-12-03 from the current Mac. Generated originally on 2026-07-04.

This file is a snapshot of what is installed, not an installer. Applying `Brewfile` or `mise install` is left to a later, explicit bootstrap.

## Homebrew Taps

- bufbuild/buf
- steipete/tap (used by cask `codexbar`)
- xcodesorg/made

## Homebrew Formulae

Top-level formulae reported by `brew leaves --installed-on-request`:

- bat
- bufbuild/buf/buf (1.75.0)
- cocoapods
- colima
- direnv
- docker
- docker-compose
- emojify
- eza
- fd
- fzf
- gh
- mise (2026.11.7)
- mole
- opencode
- rbenv
- rtk
- scrcpy
- starship
- stow
- watchman
- xcodesorg/made/xcodes (2.2.0)
- zoxide

Important installed dependency formulae also worth keeping explicit:

- ripgrep (15.2.0; installed but not a leaf)

Tracked in `Brewfile` but not currently installed:

- gitleaks

## Homebrew Casks

- android-platform-tools
- android-studio
- brave-browser
- cloudflare-warp
- codex (CLI; Homebrew cask, not a `/Applications` app)
- steipete/tap/codexbar
- font-sf-mono-nerd-font-ligaturized
- font-symbols-only-nerd-font
- ghostty
- google-chrome
- grok-build-app (Homebrew renamed the `cursor` cask; `/Applications/Cursor.app` is still present)
- ngrok
- proxyman
- raycast
- slack
- telegram
- visual-studio-code
- zen
- zulu@17

Tracked in `Brewfile` but not currently installed:

- expo-orbit (`/Applications/Expo Orbit.app` is also absent)

## mise Toolchain

Updated 2026-12-03. Source: live `~/.config/mise/config.toml` (a regular file, not the Stow symlink). Repo copy: `mise/.config/mise/config.toml`.

- node 24.22.1
- bun 1.4.3
- pnpm 10.19.0
- yarn 4.6.0
- npm:eas-cli 25
- npm:@anthropic-ai/claude-code 2.1.201
- npm:agent-react-devtools 0.4.0
- npm:@earendil-works/pi-coding-agent 1.5.2

The previous global `npm:vercel = "latest"` pin is no longer in the live config, and `vercel` is not on `PATH`. Extra unpinned versions may still exist in the mise cache (older Node, pi 0.74.2/1.3.0, eas-cli 20.5.1, pnpm 11.5.0); they were left alone.

Project pins seen earlier: `bds-user-dashboard` node 24.19.0; `birdeye-mobile` pnpm 11.5.0.

## Vite+

- vp 1.9.0 at `~/.vite-plus` (build toolchain only, `vp env off`; keeps its own internal Node runtime)
- Installed by the official installer, not Homebrew or mise. Version 1.2.0 is kept beside it for rollback. Do not add `vp` to mise or the Brewfile.

## Global npm

- corepack 0.35.0
- npm 11.13.0

## Applications Found in /Applications

- Android Studio
- Brave Browser
- Cloudflare WARP
- CodexBar
- Cursor
- Discord
- GarageBand
- Ghostty
- Google Chrome
- Grok Bot
- iMovie
- Keynote Creator Studio
- Numbers Creator Studio
- Pages Creator Studio
- Proxyman
- Qoder
- Raycast
- Safari
- Slack
- T3 Code (Beta)
- TeamViewer
- Telegram
- Visual Studio Code
- Xcode
- Zen

User Applications:

- Claude Code URL Handler

Present in the 2026-07-04 inventory but no longer in `/Applications` or `/System/Applications`: Antigravity, Codex.app, DevCleaner, Figma, iTerm, Keynote, Mac Mouse Fix, Notion, Numbers, Pages, Postman, Windows App, zoom.us. Discord, Grok Bot, Qoder, T3 Code (Beta), TeamViewer, iMovie, and the iWork Creator Studio apps are present and were not installed via Homebrew, so they are documented here only.

## Launch Agents and Daemons

User launch agents (last captured 2026-07-04; not re-scanned on 2026-12-03):

- com.github.facebook.watchman.plist
- com.google.GoogleUpdater.wake.plist
- com.google.keystone.agent.plist
- com.google.keystone.xpcservice.plist

System launch agents/daemons observed (last captured 2026-07-04):

- Cloudflare WARP daemon
- Google updater
- Logi G Hub updater
- Proxyman helper
- Xcodes helper
- Stats SMC helper
- Zoom updater and daemon

Do not remove these blindly. Disable only when you no longer use the related app or background behavior.
