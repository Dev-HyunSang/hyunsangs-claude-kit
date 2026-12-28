---
description: "How can I resume development from a closed session?"
argument-hint: ""
---

Rebuild context for the current project from its worklog notes, so a fresh session
continues where the last one left off instead of re-asking the user.

## Where worklogs live

First resolve the notes root. It differs per Claude account, so always run this and
use its output as `<notes>`; never assume a path:

```bash
printf '%s\n' "${CLAUDE_KIT_NOTES_DIR:-$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/HyunSang Park/01_Note/00_Claude}"
```

Worklogs are in `<notes>/Worklog/<project>/`, named
`YYYY-MM-DD-<slug>.md`. Written by `/worklog`. Indexed by QMD as the
`claude` collection.

## Workflow

### 1. Find the relevant notes

- Identify the current project (working directory name).
- List `Worklog/<project>/` and take the most recent note by date. If that folder
  is missing or empty, fall back to the most recent notes across all projects
  (or `qmd --index "${CLAUDE_KIT_QMD_INDEX:-index}" query -c claude "<project>"`) and say so.
- Read the latest note in full; skim the one or two before it for continuity.

### 2. Reconcile with reality

The worklog reflects the state when it was written — things may have moved since.

- `git log --oneline` and `git status` to see what has landed and what is dirty.
- Note any "Next Steps" item that is already done, and any new work not in the
  worklog.

### 3. Brief the user

- **Last session:** what was accomplished (1-3 lines).
- **Open items:** the "Next Steps" that still stand, adjusted for current git state.
- **Suggested next action:** the one thing to do first.

Then wait for the user to confirm the direction before starting work.
