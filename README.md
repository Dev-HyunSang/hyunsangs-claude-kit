# hyunsangs-claude-kit

**A personal kit of commands and hooks for getting more out of Claude Code.**

***본 프로젝트의 모든 마크다운 파일의 내용은 "영어"로 작성되었습니다.***  
***The content of all Markdown files in this project is written in "English."***

## Why this project?

- To fix a few shortcomings I keep running into with Claude Code.
- After a long session it is easy to lose track of what was actually built. Work gets done, but there is no record of it — so the next session starts from scratch.
- This kit makes Claude write that record for me (in Obsidian) and read it back when I resume.

## What's inside

| Path | Type | What it does |
|------|------|--------------|
| `commands/worklog.md` | Slash command `/worklog` | Reviews the current session (grounded in `git status` / `git log`) and writes a retrospective note — Context, What I did, Decisions / Lessons Learned, Next Steps. |
| `commands/resume.md` | Slash command `/resume` | Reads the latest worklog for the current project, reconciles it with git state, and briefs you on where to pick up. |
| `commands/troubleshoot.md` | Slash command `/troubleshoot` | Records an error that was fixed this session — symptom (verbatim error), cause, fix, environment. |
| `hooks/troubleshoot-reminder.py` | `Stop` hook | Makes Claude run `/troubleshoot auto` and `/worklog auto` on its own when a note is due. |
| `qmd/` | Setup doc + `setup.sh` | Records the current QMD config and reproduces it on another Mac in one command. See [qmd/README.md](qmd/README.md). |

When you run a command yourself, the note is previewed and saved only after you confirm. When the Stop hook runs it (`auto`), the note is saved without asking. Every saved note is indexed with [QMD](https://github.com/tobi/qmd), so later sessions can search it.

### Where notes are saved

```
~/Library/Mobile Documents/iCloud~md~obsidian/Documents/HyunSang Park/01_Note/00_Claude/
├── Worklog/<project>/YYYY-MM-DD-<slug>.md   # /worklog, read by /resume
└── Troubleshooting/YYYY-MM-DD-<slug>.md     # /troubleshoot
```

If a note with the same name already exists for today, a `## <HH:MM> update` section is appended instead of overwriting it.

## Typical workflow

1. Work with Claude Code as usual.
2. The Stop hook saves troubleshooting notes and worklogs as you go. You can still run `/troubleshoot` or `/worklog` yourself.
3. Next time, open a fresh session and run `/resume`.

## Installation

On a new Mac, wait for the Obsidian vault to sync through iCloud, then:

```bash
git clone https://github.com/Dev-HyunSang/hyunsangs-claude-kit.git
cd hyunsangs-claude-kit
./install.sh
```

The script is safe to re-run. It:

1. symlinks `commands/*.md` into `~/.claude/commands/`, so `git pull` updates them
2. adds the Stop hook to `~/.claude/settings.json` (backed up first to `settings.json.<timestamp>.bak`, other settings kept)
3. runs [`qmd/setup.sh`](qmd/README.md) to install QMD, index the notes, and register its MCP server

### A second Claude account

To use the kit with another config directory (for example a work account), give it its own notes folder and QMD index:

```bash
CLAUDE_CONFIG_DIR=~/.claude-work ./install.sh --qmd-index work \
  --notes-dir "$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/Claude Work"
```

Both values are saved under `env` in that account's `settings.json` as `CLAUDE_KIT_NOTES_DIR` and `CLAUDE_KIT_QMD_INDEX`. The script refuses to set up a separate account without them, so its notes never end up in the personal vault. The folder above syncs through iCloud, next to the personal vault but outside it. To change it later, re-run with a new `--notes-dir`; existing notes are not moved. Pick a folder outside iCloud if the notes must stay on this Mac (`~/Documents` and `~/Desktop` may be synced).

### After installing

Keep the cloned folder where it is, because the links and the hook point to it. Then restart Claude Code.

> **Note:** The default notes folder is my Obsidian vault under `$HOME`. Pass `--notes-dir` to use your own.

### Requirements

- Claude Code
- Python 3 (for the hook), Node 22+ (for QMD), and `jq` (for `install.sh`)
- An Obsidian vault (or any folder for Markdown notes)
- [QMD](https://github.com/tobi/qmd) (installed by `install.sh`)

## How the Stop hook works

The hook runs each time Claude finishes a turn and tells it to save notes when they are due.

| Note | When it fires |
|------|---------------|
| `/troubleshoot auto` | Once per session, after you type an error-related word in Korean or English (`에러`, `버그`, `error`, `fix`, `traceback`, …). Later fixes are picked up together with the worklog. |
| `/worklog auto` | After 3 points of work, then again every 15 points to refresh the same note. A file edit is 1 point and a `git commit` is 3. |

- It is a heuristic, not a judge. If there is nothing worth recording, Claude is told to just stop.
- Files changed through Bash or subagents are only counted once they are committed.
- Work done after the last refresh is not in the note. Run `/worklog` before closing if it matters.
- State is kept in `/tmp/troubleshoot-hook-<session_id>`.
- Self-check: `python3 hooks/troubleshoot-reminder.py --demo`

## References

- [Claude Code — Slash commands](https://docs.claude.com/en/docs/claude-code/slash-commands)
- [Claude Code — Hooks](https://docs.claude.com/en/docs/claude-code/hooks)
- [QMD](https://github.com/tobi/qmd)
