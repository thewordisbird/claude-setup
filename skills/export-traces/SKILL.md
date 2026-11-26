---
name: export-traces
description: Copy recent session transcripts to the local trace export folder for evaluation. Use only when the user invokes /export-traces or asks to export traces or sessions for evaluation.
disable-model-invocation: true
---

# Export traces

1. Run `~/.claude/skills/export-traces/export.sh` (add `--days N` if the user named a period). Without `--yes` it only lists.
2. Show the user the full list it printed, and the count line.
3. Ask whether to copy. Offer to mark any session they name as skipped: add its full id as a line in `~/.claude/traces/skip`.
4. Only on a yes, run it again with `--yes`. Report the last line.

The copies go to `~/.claude/traces/export`. They hold everything said in the session. Do not upload, share, or commit that folder.
