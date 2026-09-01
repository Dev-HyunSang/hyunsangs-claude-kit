---
description: "Record how an error/bug was diagnosed and fixed this session as a troubleshooting note in Obsidian, then index it with QMD."
argument-hint: ""
---

Write a troubleshooting note for an error the user asked you to handle this
session, and save it to Obsidian.

## Where the note goes

- Folder: `/Users/park.hyunsang/Documents/HyunSang_Coding/Troubleshooting`
- Filename: `YYYY-MM-DD-<slug>.md`
  - `<slug>` — 2-4 kebab-case words naming the error (e.g. `qmd-metal-shader-compile`)
- Create the folder if it does not exist yet.
- If a note with the same slug exists for today, append a `## <HH:MM> update`
  section instead of overwriting.

The `HyunSang_Coding` folder is already indexed by QMD (the `worklog`
collection), so `qmd update` picks these up automatically. Filter them by the
`tags: [troubleshooting]` frontmatter or the `Troubleshooting/` path.

## When to write one

Only when this session actually resolved (or gave up on) an error, bug, build
failure, or environment issue that the user asked you to handle. Skip routine
work with no failure.

## Workflow

### 1. Reconstruct what happened

- Record today's date and the current time.
- Find the original error: the exact message, stack trace, or failing command
  output. Keep it verbatim — do not paraphrase or trim.
- Identify what fixed it (or what was tried and why it was abandoned).

### 2. Write the note

```markdown
---
date: YYYY-MM-DD
tags: [troubleshooting]
---

# <slug as a title>

## 증상
The original error message / failing output, verbatim. Include the command that
triggered it and where it happened.

## 원인
Root cause. Why it happened.

## 해결
The fix — exact commands, code, or config changes. If unresolved, say so and note
the current workaround.

## 환경
OS, tool/runtime versions, project — whatever is needed to reproduce.
```

Write the prose in Korean. Keep error messages, commands, code, and file paths
verbatim (do not translate them).

### 3. Preview, confirm, save

- Show the full note in the chat.
- Ask the user to confirm or edit.
- On confirmation, write the file, run `qmd update` so it becomes searchable,
  and report the path.
