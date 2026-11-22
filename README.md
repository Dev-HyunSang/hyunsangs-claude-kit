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
| `hooks/troubleshoot-reminder.py` | `Stop` hook | If the session looks like it involved fixing an error, nudges Claude once to run `/troubleshoot` before finishing. |

All notes are previewed in chat and saved only after you confirm. Every saved note is indexed with [QMD](https://github.com/tobi/qmd), so later sessions can search it.

### Where notes are saved

```
~/Documents/HyunSang_Coding/
├── Worklog/<project>/YYYY-MM-DD-<slug>.md   # /worklog, read by /resume
└── Troubleshooting/YYYY-MM-DD-<slug>.md     # /troubleshoot
```

If a note with the same name already exists for today, a `## <HH:MM> update` section is appended instead of overwriting it.

## Typical workflow

1. Work with Claude Code as usual.
2. Fixed a bug? Run `/troubleshoot` (or let the Stop hook remind you).
3. Before closing the session, run `/worklog`.
4. Next time, open a fresh session and run `/resume`.

## Installation

```bash
# Commands
mkdir -p ~/.claude/commands
cp commands/*.md ~/.claude/commands/

# Hook
mkdir -p ~/.claude/hooks
cp hooks/troubleshoot-reminder.py ~/.claude/hooks/
chmod +x ~/.claude/hooks/troubleshoot-reminder.py
```

Then register the hook in `~/.claude/settings.json`:

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          { "type": "command", "command": "python3 ~/.claude/hooks/troubleshoot-reminder.py" }
        ]
      }
    ]
  }
}
```

> **Note:** The note paths are hardcoded to my Obsidian vault. Edit the paths in `commands/*.md` to point at your own vault.

### Requirements

- Claude Code
- Python 3 (for the hook)
- An Obsidian vault (or any folder for Markdown notes)
- [QMD](https://github.com/tobi/qmd) (optional, for search indexing)

## How the Stop hook works

- Scans only the messages you typed (not injected skill/hook text) for error-related keywords in Korean or English (`에러`, `버그`, `error`, `fix`, `traceback`, …).
- Fires at most once per session (uses a marker file at `/tmp/troubleshoot-hook-<session_id>`).
- It is a keyword heuristic, not a judge. If no real fix happened, Claude is told it can just stop.

## References

- [Claude Code — Slash commands](https://docs.claude.com/en/docs/claude-code/slash-commands)
- [Claude Code — Hooks](https://docs.claude.com/en/docs/claude-code/hooks)
- [QMD](https://github.com/tobi/qmd)
