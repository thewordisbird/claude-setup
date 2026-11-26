---
name: no-trace
description: Keep the current session out of trace exports. Use when the user says "no trace", "don't trace this session", "keep this session private", "leave this one out of the export", or invokes /no-trace. Works at any point in a session, including the end.
---

# No trace

Run:

```bash
~/.claude/skills/no-trace/mark.sh
```

It adds this session's id to `~/.claude/traces/skip`. The export script skips every id in that file. Tell the user the one line the script printed. If it printed an error, say the session was not marked.

To undo, the user deletes the id's line from `~/.claude/traces/skip`.
