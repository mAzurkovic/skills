#!/usr/bin/env bash
# Symlink every skill (skills/<group>/<name>) into ~/.claude/skills and every agent (agents/<name>.md)
# into ~/.claude/agents so edits here are live.
set -euo pipefail

root="$(cd "$(dirname "$0")" && pwd)"

link() {
  local target="$2/$(basename "$1")"
  if [ -L "$target" ]; then
    rm "$target"
  elif [ -e "$target" ]; then
    mv "$target" "$target.bak.$(date +%s)"
    echo "backed up existing $(basename "$1")"
  fi
  ln -s "$1" "$target"
  echo "linked $(basename "$1")"
}

skills="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
agents="${CLAUDE_AGENTS_DIR:-$HOME/.claude/agents}"
mkdir -p "$skills" "$agents"

for dir in "$root"/skills/*/*/; do link "${dir%/}" "$skills"; done
for file in "$root"/agents/*.md; do link "$file" "$agents"; done
