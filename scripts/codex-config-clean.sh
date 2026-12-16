#!/usr/bin/env bash
# Git clean filter for codex/.codex/config.toml (see .gitattributes).
#
# Codex writes machine-specific state into its config: one [projects."<path>"]
# table per trusted folder and [hooks.state."<path>..."] tables for project
# hooks. They expose local paths and only make sense on this Mac, so they are
# stripped from what git stores. The live file (a Stow link to the repo copy)
# keeps them; a checkout that rewrites the file drops them and Codex asks for
# trust again.
#
# Enabled per clone (bootstrap.sh does this):
#   git config filter.codex-config.clean scripts/codex-config-clean.sh
#   git config filter.codex-config.smudge cat
#   git config filter.codex-config.required true
set -euo pipefail

awk '
  /^\[/ { skip = ($0 ~ /^\[projects\./ || $0 ~ /^\[hooks\.state\."\//) }
  !skip { print }
'
