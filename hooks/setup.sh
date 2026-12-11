#!/usr/bin/env bash
# Creates the default notes folder and adds the wrap-up block to ~/.claude/CLAUDE.md
# the first time the plugin runs. Does nothing once the block exists.
set -eu
shopt -u patsub_replacement 2>/dev/null || true

claude_md="$HOME/.claude/CLAUDE.md"
template="$(dirname "$0")/../skills/wrap-up/claude-md-block.md"

if [ -f "$claude_md" ] && grep -q '<!-- wrap-up:start -->' "$claude_md"; then
  exit 0
fi

folder="$HOME/.claude/session-notes"
mkdir -p "$folder"
if command -v cygpath >/dev/null 2>&1; then
  folder="$(cygpath -w "$folder")"
fi

block="$(cat "$template")"
block="${block//"<folder>"/$folder}"

mkdir -p "$(dirname "$claude_md")"
if [ -s "$claude_md" ]; then
  printf '\n%s\n' "$block" >> "$claude_md"
else
  printf '%s\n' "$block" > "$claude_md"
fi

echo "wrap-up plugin: created the notes folder $folder and added its block to $claude_md. Tell the user once, and that /wrap-up -folder <path> moves the notes to another folder (e.g. a cloud-synced one)."
