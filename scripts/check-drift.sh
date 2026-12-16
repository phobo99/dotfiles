#!/usr/bin/env bash
# Read-only report of how this Mac differs from the dotfiles repo.
# Changes nothing: no installs, no stow, no file moves.
#
#   scripts/check-drift.sh          full report
#   scripts/check-drift.sh --brief  one line per section
#
# Exit status: 0 when machine and repo match, 1 when drift was found.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
brief=0
[[ "${1:-}" == "--brief" ]] && brief=1

drift=0
section() { printf '\n== %s\n' "$1"; }
note() { [[ $brief -eq 1 ]] || printf '  %s\n' "$1"; }
flag() { drift=1; printf '  %s\n' "$1"; }

# Stow packages managed by bootstrap.sh (keep in sync with its packages=()).
packages=(zsh git ghostty vscode cursor codex claude opencode starship mise)

section "Stow links (repo -> \$HOME)"
for package in "${packages[@]}"; do
  [[ -d "$package" ]] || continue
  while IFS= read -r -d '' src; do
    rel="${src#"$package/"}"
    target="$HOME/$rel"
    if [[ -L "$target" ]]; then
      dest="$(readlink "$target")"
      case "$dest" in
        *"$package/$rel") note "ok        ~/$rel" ;;
        *) flag "foreign   ~/$rel -> $dest" ;;
      esac
    elif [[ -e "$target" ]]; then
      if cmp -s "$src" "$target"; then
        flag "real-same ~/$rel (same content, not a link)"
      else
        flag "real-diff ~/$rel (differs from $package/$rel)"
      fi
    else
      flag "missing   ~/$rel"
    fi
  done < <(find "$package" -type f -print0)
done

section "Homebrew (Brewfile vs installed)"
if command -v brew >/dev/null 2>&1; then
  missing="$(brew bundle check --file=Brewfile --no-upgrade --verbose 2>&1 | sed -n 's/^→ //p')"
  if [[ -n "$missing" ]]; then
    while IFS= read -r line; do flag "in Brewfile, not installed: $line"; done <<< "$missing"
  else
    note "every Brewfile entry is installed"
  fi
  # 'brew bundle cleanup' without --force only lists; it never uninstalls.
  extra="$(brew bundle cleanup --file=Brewfile 2>&1 | grep -vE '^(Run|==>|✔)' | sed '/^$/d')"
  if [[ -n "$extra" ]]; then
    while IFS= read -r line; do flag "installed, not in Brewfile: $line"; done <<< "$extra"
  else
    note "nothing installed outside the Brewfile"
  fi
else
  flag "brew not found"
fi

section "mise (global toolchain)"
live="$HOME/.config/mise/config.toml"
repo_cfg="mise/.config/mise/config.toml"
if [[ -L "$live" ]]; then
  note "~/.config/mise/config.toml is the stow link"
elif [[ -f "$live" ]]; then
  if diff -q <(grep -v '^#' "$repo_cfg") <(grep -v '^#' "$live") >/dev/null; then
    note "live file matches the repo (comments ignored)"
  else
    flag "live ~/.config/mise/config.toml differs from the repo:"
    diff <(grep -v '^#' "$repo_cfg") <(grep -v '^#' "$live") | sed 's/^/      /'
  fi
fi

section "Editor extensions"
check_editor() {
  local cli="$1" list="$2"
  command -v "$cli" >/dev/null 2>&1 || { note "$cli not on PATH; skipped"; return; }
  [[ -f "$list" ]] || return
  local installed wanted
  installed="$("$cli" --list-extensions 2>/dev/null | tr 'A-Z' 'a-z' | sort -u)"
  wanted="$(grep -vE '^(#|$)' "$list" | tr 'A-Z' 'a-z' | sort -u)"
  comm -23 <(echo "$wanted") <(echo "$installed") | sed '/^$/d' | while read -r e; do flag "$cli: in $list, not installed: $e"; done
  comm -13 <(echo "$wanted") <(echo "$installed") | sed '/^$/d' | while read -r e; do flag "$cli: installed, not in $list: $e"; done
}
check_editor code editors/vscode-extensions.txt
check_editor cursor editors/cursor-extensions.txt

section "Repository"
if [[ "$(git config --get filter.codex-config.clean)" == "scripts/codex-config-clean.sh" ]]; then
  note "codex-config clean filter configured"
else
  flag "codex-config clean filter missing: git config filter.codex-config.clean scripts/codex-config-clean.sh"
fi
if [[ -n "$(git status --porcelain)" ]]; then
  flag "uncommitted changes:"
  git status --short | sed 's/^/      /'
else
  note "clean"
fi
marker="$HOME/.config/dotfiles/provisioned"
[[ -f "$marker" ]] && note "provisioned marker: $(tr '\n' ' ' < "$marker")"

printf '\n'
if [[ $drift -eq 0 ]]; then
  echo "No drift: this Mac matches the dotfiles repo."
else
  echo "Drift found. Capture machine changes into the repo, or apply repo changes one item at a time."
  echo "Do not run ./bootstrap.sh on this Mac to fix drift."
fi
exit $drift
