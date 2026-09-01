---
description: "How can I resume development from a closed session?"
argument-hint: ""
---

Rebuild context for the current project from its worklog notes, so a fresh session
continues where the last one left off instead of re-asking the user.

## Where worklogs live

`/Users/park.hyunsang/Documents/HyunSang_Coding/Worklog/`, named
`YYYY-MM-DD-<project>-<slug>.md`. Written by `/worklog`. Indexed by QMD as the
`worklog` collection.

## Workflow

### 1. Find the relevant notes

- Identify the current project (working directory name).
- List the Worklog folder (or `qmd query -c worklog "<project>"`), keep the notes
  whose `<project>` matches, and take the most recent by date. If none match, fall
  back to the most recent notes overall and say so.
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
