#!/usr/bin/env python3
"""Stop hook: if the session was about handling an error, nudge Claude to run
/troubleshoot once before finishing.

Heuristic only — fires at most once per session. If no real fix happened,
Claude is told it may just stop.
"""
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


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except Exception:
        return 0

    if payload.get("stop_hook_active"):
        return 0  # already nudged this turn — don't loop

    session_id = payload.get("session_id") or "unknown"
    marker = f"/tmp/troubleshoot-hook-{session_id}"
    if os.path.exists(marker):
        return 0

    transcript = payload.get("transcript_path")
    if not transcript or not os.path.exists(transcript):
        return 0

    hit = False
    with open(transcript, encoding="utf-8", errors="ignore") as fh:
        for line in fh:
            try:
                ev = json.loads(line)
            except Exception:
                continue
            if ev.get("type") != "user":
                continue
            content = ev.get("message", {}).get("content", "")
            if isinstance(content, list):
                content = " ".join(
                    c.get("text", "") for c in content if isinstance(c, dict)
                )
            if isinstance(content, str) and INTENT.search(content):
                hit = True
                break

    if not hit:
        return 0

    try:
        open(marker, "w").close()
    except Exception:
        pass

    reason = (
        "This session looks like it involved handling an error or bug. "
        "If you actually diagnosed and fixed (or abandoned) a concrete error this "
        "session, run the /troubleshoot flow now to save a troubleshooting note. "
        "If there was no real error fix, just stop — no note needed."
    )
    print(json.dumps({"decision": "block", "reason": reason}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
