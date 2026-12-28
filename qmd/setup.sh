#!/usr/bin/env bash
# Reproduce this kit's QMD setup on a new Mac. Idempotent: safe to re-run.
# Usage: [QMD_INDEX=name] qmd/setup.sh [vault_notes_dir]
set -euo pipefail

QMD_VERSION="2.5.3"  # minimum; a newer install is kept
NOTES_DIR="${1:-$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/HyunSang Park/01_Note/00_Claude}"
CONFIG_DIR="${QMD_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/qmd}"
INDEX="${QMD_INDEX:-index}"  # separate config + database per Claude account
CONFIG="$CONFIG_DIR/$INDEX.yml"

command -v node >/dev/null || { echo "node not found (install Node 22+, e.g. via nvm)"; exit 1; }
[ -d "$NOTES_DIR" ] || { echo "notes dir not found: $NOTES_DIR (wait for iCloud sync or pass a path)"; exit 1; }

# 1. Install CLI if missing or older. `qmd --version` prints "qmd X.Y.Z (hash)".
installed="$(qmd --version 2>/dev/null | awk '{print $2}' || true)"
if [ -z "$installed" ] || [ "$(printf '%s\n' "$QMD_VERSION" "$installed" | sort -V | head -n1)" != "$QMD_VERSION" ]; then
  npm install -g "@tobilu/qmd@$QMD_VERSION"
fi

# 2. Collection "claude"; re-created when the notes folder changed (notes are untouched)
current="$(qmd --index "$INDEX" collection show claude 2>/dev/null | sed -n 's/^ *Path: *//p' || true)"
if [ "$current" != "$NOTES_DIR" ]; then
  if [ -n "$current" ]; then qmd --index "$INDEX" collection remove claude; fi
  qmd --index "$INDEX" collection add "$NOTES_DIR" --name claude --mask "**/*.md"
fi

# 3. Pin models. `collection add` seeds a models block from $QMD_EMBED_MODEL,
#    and index.yml beats the env var afterwards, so force the values here.
EMBED="hf:ggml-org/embeddinggemma-300M-GGUF/embeddinggemma-300M-Q8_0.gguf"
GENERATE="hf:tobil/qmd-query-expansion-1.7B-gguf/qmd-query-expansion-1.7B-q4_k_m.gguf"
RERANK="hf:ggml-org/Qwen3-Reranker-0.6B-Q8_0-GGUF/qwen3-reranker-0.6b-q8_0.gguf"
grep -q '^models:' "$CONFIG" || printf 'models:\n' >>"$CONFIG"
for kv in "embed=$EMBED" "generate=$GENERATE" "rerank=$RERANK"; do
  k=${kv%%=*} v=${kv#*=}
  if grep -q "^  $k:" "$CONFIG"; then
    sed -i '' "s|^  $k:.*|  $k: $v|" "$CONFIG"   # ponytail: BSD sed, macOS only
  else
    sed -i '' "/^models:/a\\
  $k: $v
" "$CONFIG"
  fi
done

# 4. Index + embed (first run downloads models, ~2.2 GB, into ~/.cache/qmd/models)
qmd --index "$INDEX" update
qmd --index "$INDEX" embed

# 5. Register MCP server for Claude Code (user scope)
if command -v claude >/dev/null && ! claude mcp get qmd >/dev/null 2>&1; then
  claude mcp add -s user qmd -- "$(command -v qmd)" --index "$INDEX" mcp
fi

qmd --index "$INDEX" status
