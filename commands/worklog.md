---
description: "Summarize what you did during the current session and save it as a worklog note in Obsidian. Preview it, confirm it, and then save it. With `auto`, save it without asking."
argument-hint: "[auto]"
---

Write a retrospective worklog note for the current session and save it to Obsidian.

## Where the note goes

First resolve the notes root. It differs per Claude account, so always run this and
use its output as `<notes>`; never assume a path:

```bash
printf '%s\n' "${CLAUDE_KIT_NOTES_DIR:-$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/HyunSang Park/01_Note/00_Claude}"
```

- Folder: `<notes>/Worklog/<project>`
  - `<project>` — the working directory name
- Filename: `YYYY-MM-DD-<slug>.md`
  - `<slug>` — 2-4 kebab-case words naming the main thing worked on
- Create the project folder if it does not exist yet.
- If that file already exists (same topic, same day), append a `## <HH:MM> update`
  section instead of overwriting.

The notes root is indexed by QMD as the `claude` collection.

## Workflow

### 1. Context collection

- Record today's date and the current time.
- Identify the working directory and project name.
- Ground "what changed" in fact with `git status` and `git log --oneline`.

### 2. Session retrospective (do not simply copy and paste tool output)

Write for a future reader — usually the user, weeks later — who has forgotten the
details. Use this structure:

```markdown
---
date: YYYY-MM-DD
project: <project>
tags: [worklog]
---

# <slug as a title>

## Context
What you were trying to do, and why — request, motivation, constraints.

## What I did
What was actually changed or decided. Omit simple exploration, failed attempts,
and minor trial-and-error.

## Decisions / Lessons Learned
Key trade-offs and the reasons behind them; new insights worth remembering.

## Next Steps
Unresolved issues, follow-up tasks, TODO — specific enough that `/resume` can act
on them.
```

Write the body in the language the user used this session (their vault notes are
usually Korean). Keep error messages, code, and file paths verbatim.

### 3. Preview, confirm, save

If the argument is `auto` (the Stop hook runs it this way), skip the preview and
confirmation:

- If this session already saved a worklog note, revise that note in place so it covers
  the whole session. Do not create a second one.
- Leave out secrets (API keys, tokens, passwords), since nobody reviews the note first.
- Save, index with the command below, and report only the path in one line.

Otherwise:

- Show the full note in the chat.
- Ask the user to confirm or edit.
- On confirmation, write the file, run `qmd --index "${CLAUDE_KIT_QMD_INDEX:-index}" update && qmd --index "${CLAUDE_KIT_QMD_INDEX:-index}" embed` so it
  becomes searchable, and report the path.
