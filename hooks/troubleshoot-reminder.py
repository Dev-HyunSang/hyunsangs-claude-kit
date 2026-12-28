#!/usr/bin/env python3
"""Stop hook: make Claude save notes on its own via `/troubleshoot auto` and
`/worklog auto`.

- troubleshoot: once per session, when the user typed an error-related word.
- worklog: once enough work is done (edits / commits), then again after every
  further WORK_NEXT points. The re-run also picks up later error fixes.

Heuristic only. Claude is told to just stop if there is nothing to record.
"""
from __future__ import annotations  # macOS system python3 is 3.9

import json
import os
import re
import sys

# ponytail: keyword gate, not an LLM judge. Widen the list if it misses cases.
INTENT = re.compile(
    r"오류|에러|버그|고쳐|고쳐줘|안\s?돼|안\s?됨|실패|깨졌|traceback|exception|"
    r"\berror\b|\bbug\b|\bfix\b|stack ?trace|not working|failing",
    re.IGNORECASE,
)
INJECTED = re.compile(r"<(system-reminder|task-notification)>.*?</\1>", re.DOTALL)
COMMIT = re.compile(r"(?:^|[;&|\n])\s*(?:rtk\s+)?git\s+(?:-C\s+\S+\s+)?commit\b")
EDIT_TOOLS = {"Edit", "Write", "NotebookEdit"}

# ponytail: files changed through Bash or subagents are only seen once committed.
COMMIT_POINTS = 3
WORK_FIRST = 3   # points before the first worklog (1 commit or 3 edits)
WORK_NEXT = 15   # further points before the worklog is refreshed


def scan(lines) -> tuple[bool, int]:
    """Return (user mentioned an error, work points so far)."""
    hit, work = False, 0
    for line in lines:
        try:
            ev = json.loads(line)
            content = ev["message"]["content"]
        except Exception:
            continue
        blocks = [{"type": "text", "text": content}] if isinstance(content, str) else content
        blocks = [b for b in blocks or [] if isinstance(b, dict)]
        if ev.get("type") == "assistant":
            for b in blocks:
                if b.get("type") != "tool_use":
                    continue
                if b.get("name") in EDIT_TOOLS:
                    work += 1
                elif b.get("name") == "Bash":
                    cmd = str((b.get("input") or {}).get("command", ""))
                    work += COMMIT_POINTS * len(COMMIT.findall(cmd))
        # isMeta = injected skill bodies / hook feedback, not typed by the user
        elif ev.get("type") == "user" and not ev.get("isMeta") and not hit:
            text = " ".join(b.get("text") or "" for b in blocks)
            hit = bool(INTENT.search(INJECTED.sub("", text)))
    return hit, work


def decide(hit: bool, work: int, state: dict) -> tuple[str | None, dict]:
    """Return (reason to keep going or None, new state)."""
    logged = state.get("work", 0)
    worklog = work - logged >= (WORK_NEXT if logged else WORK_FIRST)
    trouble = hit and not state.get("troubleshoot")
    if not (worklog or trouble):
        return None, state

    steps = []
    if trouble or (worklog and hit):
        steps.append(
            "If a concrete error was actually diagnosed and fixed (or abandoned) "
            "and has no note yet, run the /troubleshoot skill with the argument `auto`."
        )
    if worklog:
        steps.append(
            "Run the /worklog skill with the argument `auto`. If this session "
            "already has a worklog note, update that note."
        )
    reason = (
        "Automatic note-taking, set up by the user. "
        + " ".join(steps)
        + " Save without asking for confirmation. If there is nothing worth "
        "recording, or the work is still waiting on the user, just stop."
    )
    return reason, {
        "work": work if worklog else logged,
        "troubleshoot": bool(state.get("troubleshoot") or trouble),
    }


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except Exception:
        return 0

    if payload.get("stop_hook_active"):
        return 0  # already nudged this turn — don't loop

    transcript = payload.get("transcript_path")
    if not transcript or not os.path.exists(transcript):
        return 0

    marker = f"/tmp/troubleshoot-hook-{payload.get('session_id') or 'unknown'}"
    try:
        with open(marker, encoding="utf-8") as fh:
            state = json.load(fh)
    except Exception:
        state = {}

    with open(transcript, encoding="utf-8", errors="ignore") as fh:
        reason, state = decide(*scan(fh), state)
    if not reason:
        return 0

    try:
        with open(marker, "w", encoding="utf-8") as fh:
            json.dump(state, fh)
    except Exception:
        return 0  # can't remember the nudge, so don't risk nudging every turn

    print(json.dumps({"decision": "block", "reason": reason}))
    return 0


def demo() -> None:
    def user(text, **kw):
        return json.dumps({"type": "user", "message": {"content": text}, **kw})

    def tool(name, **inp):
        block = {"type": "tool_use", "name": name, "input": inp}
        return json.dumps({"type": "assistant", "message": {"content": [block]}})

    assert scan([user("에러 고쳐줘")]) == (True, 0)
    assert scan([user("error", isMeta=True)]) == (False, 0)
    assert scan([user("hi <system-reminder>bug</system-reminder>")]) == (False, 0)
    assert scan(["not json", tool("Edit"), tool("Read")]) == (False, 1)
    assert scan([tool("Bash", command="git add . && git commit -m x")]) == (False, 3)
    assert scan([tool("Bash", command="grep 'git commit' x")]) == (False, 0)

    assert decide(False, 2, {})[0] is None
    reason, st = decide(False, 3, {})
    assert "/worklog" in reason and "/troubleshoot" not in reason
    assert decide(False, 17, st)[0] is None
    assert "/worklog" in decide(False, 18, st)[0]
    reason, st = decide(True, 0, {})
    assert "/troubleshoot" in reason and "/worklog" not in reason
    assert decide(True, 0, st)[0] is None
    assert "/troubleshoot" in decide(True, 3, st)[0]  # later fixes ride along
    print("ok")


if __name__ == "__main__":
    if sys.argv[1:] == ["--demo"]:
        demo()
    else:
        sys.exit(main())
