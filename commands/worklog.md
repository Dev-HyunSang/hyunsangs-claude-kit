---
description: "Summarize what you did during the current session and save it as a worklog note in Obsidian. Preview it, confirm it, and then save it."
argument-hint: ""
---

Write a retrospective worklog note for the current session and save it to Obsidian.

## Where the note goes

- Folder: `/Users/park.hyunsang/Documents/HyunSang_Coding/Worklog/<project>`
  - `<project>` — the working directory name
- Filename: `YYYY-MM-DD-<slug>.md`
  - `<slug>` — 2-4 kebab-case words naming the main thing worked on
- Create the project folder if it does not exist yet.
- If that file already exists (same topic, same day), append a `## <HH:MM> update`
  section instead of overwriting.

This lives in the `HyunSang_Coding` Obsidian vault, indexed by QMD as the
`worklog` collection.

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

- Show the full note in the chat.
- Ask the user to confirm or edit.
- On confirmation, write the file, run `qmd update -c worklog` so it becomes
  searchable, and report the path.
