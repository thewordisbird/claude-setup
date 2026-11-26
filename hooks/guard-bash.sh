#!/bin/bash
# Runs before every Bash command. Exit 2 blocks the command and shows the message to Claude.
input=$(cat)
. "$(dirname "$0")/log-block.sh"
cmd=$(jq -r '.tool_input.command // ""' <<<"$input")

# git stash: the stash is shared across worktrees. Only tagged pushes and read/apply/drop pass.
while IFS= read -r part; do
  [ -z "$part" ] && continue
  if ! grep -Eq '^git stash +(list|show|apply|drop|push .*-m)' <<<"$part"; then
    log_block guard-bash stash
    echo "Blocked: '$part'. The stash is shared with other sessions. Make a WIP commit, or use: git stash push -u -m <unique-tag>, then git stash apply <sha>." >&2
    exit 2
  fi
done < <(grep -oE '(^|[;&|(])[[:space:]]*git stash[^;&|]*' <<<"$cmd" | sed -E 's/^[;&|(]?[[:space:]]*//')
# Only matches where a command can start (line start, or after ; & | or a bracket), so the
# words inside a message or a file being written do not trigger it.

exit 0
