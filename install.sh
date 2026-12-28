#!/usr/bin/env bash
# Set up this kit on a Mac: slash commands, Stop hook, QMD. Safe to re-run.
# Usage: ./install.sh
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
SETTINGS="$CLAUDE_DIR/settings.json"
BACKUP_SUFFIX="$(date +%Y%m%d-%H%M%S).bak"  # unique, so older backups survive

for c in jq node python3; do
  command -v "$c" >/dev/null || { echo "$c not found, install it first"; exit 1; }
done

# 1. Commands: symlinks, so `git pull` updates them
mkdir -p "$CLAUDE_DIR/commands"
for f in "$KIT"/commands/*.md; do
  dest="$CLAUDE_DIR/commands/$(basename "$f")"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then mv "$dest" "$dest.$BACKUP_SUFFIX"; fi
  ln -sfn "$f" "$dest"
done
echo "commands: linked"

# 2. Stop hook: add once, keep every other setting
[ -s "$SETTINGS" ] || echo '{}' >"$SETTINGS"
if jq -e '[.hooks.Stop[]?.hooks[]?.command // ""] | any(contains("troubleshoot-reminder.py"))' "$SETTINGS" >/dev/null; then
  echo "hook: already registered"
else
  new="$(jq --arg c "python3 \"$KIT/hooks/troubleshoot-reminder.py\"" \
    '.hooks.Stop += [{hooks: [{type: "command", command: $c, timeout: 10}]}]' "$SETTINGS")"
  cp "$SETTINGS" "$SETTINGS.$BACKUP_SUFFIX"
  printf '%s\n' "$new" >"$SETTINGS"
  echo "hook: registered (backup: $SETTINGS.$BACKUP_SUFFIX)"
fi

# 3. QMD: install, index, register the MCP server
"$KIT/qmd/setup.sh"

echo "Done. Restart Claude Code."
