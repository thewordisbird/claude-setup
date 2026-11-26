#!/bin/bash
# Sourced by the hooks. log_block <hook> <check> adds one line to the local block log:
# time, session id, hook, check, branch, folder (tab separated). The log never leaves this machine.
log_block() {
  local dir="$HOME/.claude/traces" cwd
  cwd=$(jq -r '.cwd // "."' <<<"$input")
  mkdir -p "$dir"
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    "$(jq -r '.session_id // "-"' <<<"$input")" \
    "$1" "$2" \
    "$(git -C "$cwd" branch --show-current 2>/dev/null)" \
    "$cwd" >>"$dir/hook-blocks.log"
}
