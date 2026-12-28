# QMD setup

[QMD](https://github.com/tobi/qmd) indexes the Obsidian notes written by `/worklog` and `/troubleshoot`, so Claude Code can search them through the `qmd` MCP server.

Snapshot as of 2026-11-24.

## Current configuration

| Item | Value |
|------|-------|
| CLI | `@tobilu/qmd` **2.5.3**, installed globally with npm (Node v24.16.0 via nvm) |
| Config | `~/.config/qmd/index.yml` |
| Index | `~/.cache/qmd/index.sqlite` |
| Models | `~/.cache/qmd/models/` (~2.2 GB, downloaded on first use) |
| Collection | `claude` → `~/Library/Mobile Documents/iCloud~md~obsidian/Documents/HyunSang Park/01_Note/00_Claude`, mask `**/*.md` |
| Contexts | none |
| MCP | user scope, `stdio`: `<abs path to qmd> mcp` |

`~/.config/qmd/index.yml`:

```yaml
collections:
  claude:
    path: /Users/<user>/Library/Mobile Documents/iCloud~md~obsidian/Documents/HyunSang Park/01_Note/00_Claude
    pattern: "**/*.md"
models:
  embed: hf:ggml-org/embeddinggemma-300M-GGUF/embeddinggemma-300M-Q8_0.gguf
  generate: hf:tobil/qmd-query-expansion-1.7B-gguf/qmd-query-expansion-1.7B-q4_k_m.gguf
  rerank: hf:ggml-org/Qwen3-Reranker-0.6B-Q8_0-GGUF/qwen3-reranker-0.6b-q8_0.gguf
```

## Set up on another Mac

The notes live in iCloud, so they sync on their own. Only QMD itself needs to be set up.

```bash
git clone <this repo> && cd hyunsangs-claude-kit
./qmd/setup.sh                 # or: ./qmd/setup.sh "/path/to/notes"
```

The script is safe to re-run. It:

1. installs `@tobilu/qmd@2.5.3` (`npm i -g`) if QMD is missing or older; a newer version is kept
2. adds the `claude` collection (`qmd collection add <dir> --name claude --mask "**/*.md"`)
3. writes the `models:` block into `index.yml`
4. runs `qmd update` and `qmd embed` (the first run downloads the models)
5. runs `claude mcp add -s user qmd -- $(command -v qmd) --index index mcp`

Set `QMD_INDEX=<name>` to use a separate config (`<name>.yml`) and database (`<name>.sqlite`). `install.sh --qmd-index` does this for a second Claude account.

Then restart Claude Code and run `claude mcp get qmd`. It should report `✔ Connected`.

## Gotchas

- **The MCP command is an absolute nvm path.** Claude Code doesn't load nvm, so a bare `qmd` may not be found. If you switch Node versions, reinstall qmd and re-register: `claude mcp remove qmd -s user` and then step 5.
- **`index.yml` wins over `QMD_EMBED_MODEL`.** The models are resolved as `config.embed || $QMD_EMBED_MODEL || default`. If you change the embed model, run `qmd embed -f`, because the old vectors don't work with a different model.
- **`ggml_metal_library_init_from_source: error compiling source`** during `qmd embed` is harmless. It comes from a Metal tensor-API probe, and the GPU is still used.
- **Downloads can stop partway.** A leftover `*.ipull` file in `~/.cache/qmd/models/` is an incomplete download. Delete it and run `qmd query "test"` to download it again.
- After writing notes, run `qmd update && qmd embed` (the `/worklog` and `/troubleshoot` commands already run both).
