#!/usr/bin/env bash
# Set up this kit on a Mac: slash commands, Stop hook, QMD. Safe to re-run.
# Usage: ./install.sh [--notes-dir DIR] [--qmd-index NAME]
# Second Claude account: CLAUDE_CONFIG_DIR=~/.claude-work ./install.sh --notes-dir ~/claude-work-notes --qmd-index work
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SETTINGS="$CLAUDE_DIR/settings.json"
BACKUP_SUFFIX="$(date +%Y%m%d-%H%M%S).bak"  # unique, so older backups survive

for c in jq node python3; do
  command -v "$c" >/dev/null || { echo "$c not found, install it first"; exit 1; }
done

NOTES_DIR="" QMD_INDEX=""
while [ $# -gt 0 ]; do
  case "$1" in
    --notes-dir) NOTES_DIR="${2:?--notes-dir needs a value}"; shift 2 ;;
    --qmd-index) QMD_INDEX="${2:?--qmd-index needs a value}"; shift 2 ;;
    *) echo "unknown option: $1"; exit 1 ;;
  esac
done
case "$NOTES_DIR" in ""|/*) ;; *) echo "--notes-dir must be an absolute path"; exit 1 ;; esac

# Options are remembered in settings.json, so a re-run needs no flags
mkdir -p "$CLAUDE_DIR"
[ -s "$SETTINGS" ] || echo '{}' >"$SETTINGS"
NOTES_DIR="${NOTES_DIR:-$(jq -r '.env.CLAUDE_KIT_NOTES_DIR // ""' "$SETTINGS")}"
QMD_INDEX="${QMD_INDEX:-$(jq -r '.env.CLAUDE_KIT_QMD_INDEX // ""' "$SETTINGS")}"
# Never let a second account fall back to the personal vault or index
if [ "$CLAUDE_DIR" != "$HOME/.claude" ] && { [ -z "$NOTES_DIR" ] || [ -z "$QMD_INDEX" ]; }; then
  echo "$CLAUDE_DIR is a separate account: pass --notes-dir and --qmd-index"; exit 1
fi

# 1. Commands: symlinks, so `git pull` updates them
mkdir -p "$CLAUDE_DIR/commands"
for f in "$KIT"/commands/*.md; do
  dest="$CLAUDE_DIR/commands/$(basename "$f")"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then mv "$dest" "$dest.$BACKUP_SUFFIX"; fi
  ln -sfn "$f" "$dest"
done
echo "commands: linked"

# 2. Stop hook: add once, keep every other setting
if jq -e '[.hooks.Stop[]?.hooks[]?.command // ""] | any(contains("troubleshoot-reminder.py"))' "$SETTINGS" >/dev/null; then
  echo "hook: already registered"
else
  new="$(jq --arg c "python3 \"$KIT/hooks/troubleshoot-reminder.py\"" \
    '.hooks.Stop += [{hooks: [{type: "command", command: $c, timeout: 10}]}]' "$SETTINGS")"
  cp "$SETTINGS" "$SETTINGS.$BACKUP_SUFFIX"
  printf '%s\n' "$new" >"$SETTINGS"
  echo "hook: registered (backup: $SETTINGS.$BACKUP_SUFFIX)"
fi

# 3. Notes location and QMD index, read by the commands
new="$(jq --arg n "$NOTES_DIR" --arg q "$QMD_INDEX" '
  if $n != "" then .env.CLAUDE_KIT_NOTES_DIR = $n else . end
  | if $q != "" then .env.CLAUDE_KIT_QMD_INDEX = $q else . end' "$SETTINGS")"
if [ "$new" != "$(jq . "$SETTINGS")" ]; then
  [ -e "$SETTINGS.$BACKUP_SUFFIX" ] || cp "$SETTINGS" "$SETTINGS.$BACKUP_SUFFIX"
  printf '%s\n' "$new" >"$SETTINGS"
  echo "notes: $NOTES_DIR (QMD index: ${QMD_INDEX:-index})"
fi
if [ -n "$NOTES_DIR" ]; then mkdir -p "$NOTES_DIR"; fi

# 4. QMD: install, index, register the MCP server
QMD_INDEX="${QMD_INDEX:-index}" "$KIT/qmd/setup.sh" ${NOTES_DIR:+"$NOTES_DIR"}

echo "Done. Restart Claude Code."
