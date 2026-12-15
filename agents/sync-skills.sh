#!/usr/bin/env bash
# Link personal agent skills from github.com/phobo99/skills into every agent's
# skill directory. Safe to re-run: it only creates, updates or removes links it
# owns, and never replaces a real directory or someone else's link.
#
#   agents/sync-skills.sh            clone or fast-forward the checkout, then link
#   agents/sync-skills.sh --unlink   remove only the links this script created
#   agents/sync-skills.sh --status   show where each skill link points
#
# Environment overrides (useful for testing or forks):
#   SKILLS_REPO_URL   default https://github.com/phobo99/skills.git
#   SKILLS_CHECKOUT   default ~/.local/share/agent-skills
#   CLAUDE_CONFIG_DIR default ~/.claude
set -euo pipefail

url="${SKILLS_REPO_URL:-https://github.com/phobo99/skills.git}"
checkout="${SKILLS_CHECKOUT:-$HOME/.local/share/agent-skills}"
shared="$HOME/.agents/skills"                    # Codex, OpenCode, Pi, Cursor
claude="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills" # Claude Code
mode=sync

case "${1:-}" in
  '') ;;
  --unlink) mode=unlink ;;
  --status) mode=status ;;
  -h|--help) sed -n '2,14p' "$0"; exit 0 ;;
  *) echo "usage: $0 [--unlink | --status]" >&2; exit 2 ;;
esac

# Links in $1 that point into the checkout are "ours".
prune_links() {
  local dir="$1" target name
  [[ -d "$dir" ]] || return 0
  for target in "$dir"/*; do
    [[ -L "$target" ]] || continue
    name="${target##*/}"
    [[ "$(readlink "$target")" == "$checkout/$name" ]] || continue
    if [[ "$mode" == unlink || ! -f "$checkout/$name/SKILL.md" ]]; then
      rm "$target"
      echo "unlinked $target"
    fi
  done
}

if [[ "$mode" == status ]]; then
  for dir in "$shared" "$claude"; do
    echo "$dir:"
    for target in "$dir"/*; do
      [[ -L "$target" ]] && echo "  ${target##*/} -> $(readlink "$target")"
    done
  done
  exit 0
fi

if [[ "$mode" == unlink ]]; then
  prune_links "$shared"
  prune_links "$claude"
  exit 0
fi

if [[ -e "$checkout" || -L "$checkout" ]]; then
  if [[ -L "$checkout" || ! -d "$checkout/.git" ]] ||
     [[ "$(git -C "$checkout" config --get remote.origin.url)" != "$url" ]]; then
    echo "not the skills checkout: $checkout (expected a clone of $url)" >&2
    exit 1
  fi
  if [[ -n "$(git -C "$checkout" status --porcelain)" ]]; then
    echo "commit or move local changes before updating $checkout" >&2
    exit 1
  fi
  git -C "$checkout" pull --ff-only --quiet
else
  mkdir -p "${checkout%/*}"
  git clone --quiet -- "$url" "$checkout"
fi

link_skill() {
  local source="$1" target="$2"
  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    return 0
  fi
  if [[ -e "$target" || -L "$target" ]]; then
    echo "kept existing $target (not managed by this script)" >&2
  else
    ln -s "$source" "$target"
    echo "linked $target"
  fi
}

mkdir -p "$shared" "$claude"
for source in "$checkout"/*; do
  [[ -f "$source/SKILL.md" ]] || continue
  name="${source##*/}"
  link_skill "$source" "$shared/$name"
  link_skill "$source" "$claude/$name"
done
prune_links "$shared"
prune_links "$claude"
echo "skills at $(git -C "$checkout" rev-parse --short HEAD) from $url"
