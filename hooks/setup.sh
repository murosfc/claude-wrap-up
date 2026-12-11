#!/usr/bin/env bash
# Runs at every session start. Keeps the wrap-up block (notes folder and instructions)
# in the right memory file: ~/.claude/CLAUDE.md when the plugin is enabled for the user,
# otherwise the project's CLAUDE.local.md (kept out of git). The notes folder comes from
# ~/.claude/wrap-up.conf, shared by all projects. Writes only when the block is missing
# or out of date.
set -eu
shopt -u patsub_replacement 2>/dev/null || true

config="$HOME/.claude/wrap-up.conf"
template="$(dirname "$0")/../skills/wrap-up/claude-md-block.md"
project_dir="${CLAUDE_PROJECT_DIR:-$PWD}"
start_marker='<!-- wrap-up:start -->'
end_marker='<!-- wrap-up:end -->'

# Converts a path to the format bash tools need (Git Bash on Windows) or to the native format.
to_unix() { if command -v cygpath >/dev/null 2>&1; then cygpath -u "$1"; else printf '%s' "$1"; fi; }
to_native() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else printf '%s' "$1"; fi; }

# True when the settings file enables this plugin.
enabled_in() { [ -f "$1" ] && grep -Eq '"wrap-up@claude-wrap-up"[[:space:]]*:[[:space:]]*true' "$1"; }

if enabled_in "$HOME/.claude/settings.json" ||
   ! { enabled_in "$project_dir/.claude/settings.json" || enabled_in "$project_dir/.claude/settings.local.json"; }; then
  target="$HOME/.claude/CLAUDE.md"
else
  target="$project_dir/CLAUDE.local.md"
fi

folder=""
if [ -f "$config" ]; then
  folder="$(sed -n 's/^folder=//p' "$config" | head -n 1 | tr -d '\r')"
fi
if [ -z "$folder" ]; then
  mkdir -p "$HOME/.claude"
  folder="$(to_native "$HOME/.claude/session-notes")"
  printf 'folder=%s\n' "$folder" > "$config"
fi
mkdir -p "$(to_unix "$folder")" 2>/dev/null || true

block="$(tr -d '\r' < "$template")"
block="${block//"<folder>"/$folder}"

current=""
if [ -f "$target" ]; then
  current="$(tr -d '\r' < "$target" | awk -v s="$start_marker" -v e="$end_marker" 'index($0, s) {f = 1} f {print} index($0, e) {f = 0}')"
fi
if [ "$current" = "$block" ]; then
  exit 0
fi

mkdir -p "$(dirname "$target")"
if [ -n "$current" ]; then
  block_file="$target.wrap-up-block.tmp"
  printf '%s\n' "$block" > "$block_file"
  awk -v s="$start_marker" -v e="$end_marker" -v bf="$block_file" '
    index($0, s) { while ((getline line < bf) > 0) print line; skip = 1; next }
    skip && index($0, e) { skip = 0; next }
    !skip { print }' "$target" > "$target.wrap-up.tmp"
  mv "$target.wrap-up.tmp" "$target"
  rm -f "$block_file"
  exit 0
fi

if [ -s "$target" ]; then
  printf '\n%s\n' "$block" >> "$target"
else
  printf '%s\n' "$block" > "$target"
fi

if [ "$target" = "$project_dir/CLAUDE.local.md" ] &&
   git -C "$project_dir" rev-parse --git-dir >/dev/null 2>&1 &&
   ! git -C "$project_dir" check-ignore -q CLAUDE.local.md; then
  exclude="$(cd "$project_dir" && git rev-parse --path-format=absolute --git-path info/exclude)"
  mkdir -p "$(dirname "$exclude")"
  printf 'CLAUDE.local.md\n' >> "$exclude"
fi

echo "wrap-up plugin: notes folder is $folder; its block was added to $target. Tell the user once, and that /wrap-up -folder <path> moves the notes to another folder (e.g. a cloud-synced one)."
