#!/bin/bash
# Adds the current session to the skip file, so export-traces never copies it.
id=${CLAUDE_CODE_SESSION_ID:?no session id in this shell, so nothing was marked}
skip="$HOME/.claude/traces/skip"
mkdir -p "$(dirname "$skip")"
grep -qx "$id" "$skip" 2>/dev/null || echo "$id" >>"$skip"
echo "Session $id will not be exported."
