#!/bin/bash
# Checks a branch against main. Exit 2 blocks and shows the message to Claude.
#   pr-size.sh warn  -> after each edit: size check only.
#   pr-size.sh gate  -> before 'gh pr create' and 'git push': size, migration alone, moved-and-edited, comment check.
# Size: at most LIMIT changed lines (added + deleted). Not counted: tests, lockfile, snapshots, generated code.
# The user's overrides for one branch:
#   git config branch.<branch>.pr-size-ok "<reason>"   size
#   git config branch.<branch>.pr-mix-ok  "<reason>"   migration, moved-and-edited and comment checks
LIMIT=250
MOVE_MIN=90   # a moved file under this % similarity counts as moved and edited
mode=$1
input=$(cat)
. "$(dirname "$0")/log-block.sh"
cwd=$(jq -r '.cwd // "."' <<<"$input")
cd "$cwd" 2>/dev/null || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

if [ "$mode" = gate ]; then
  jq -r '.tool_input.command // ""' <<<"$input" | grep -Eq 'gh pr create|(^|[;&|(])[[:space:]]*git push' || exit 0
fi

branch=$(git branch --show-current)
base=$(git merge-base origin/main HEAD 2>/dev/null) || exit 0
fail=0

# 1. Size.
if [ -z "$(git config "branch.$branch.pr-size-ok")" ]; then
  n=$(git diff --numstat "$base" -- . \
    ':(exclude)pnpm-lock.yaml' ':(exclude,glob)**/*.snap' ':(exclude,glob)**/generated/**' \
    ':(exclude,glob)**/*.test.*' ':(exclude,glob)**/*.spec.*' \
    ':(exclude,glob)**/__tests__/**' ':(exclude,glob)**/tests/**' \
    | awk '$1 != "-" { s += $1 + $2 } END { print s + 0 }')
  if [ "$n" -gt "$LIMIT" ]; then
    log_block "pr-size $mode" size
    echo "This branch is at $n changed lines. The limit is $LIMIT (tests and generated files not counted)." >&2
    echo "Stop here. Tell the user the count and propose where to split into stacked pull requests. Do not continue or open the pull request until they answer." >&2
    echo "Also show the user this line, word for word. To allow this one branch to go over, they run: git config branch.$branch.pr-size-ok \"<reason>\"" >&2
    fail=1
  fi
fi

if [ "$mode" = gate ] && [ -z "$(git config "branch.$branch.pr-mix-ok")" ]; then
  # 2. A migration goes alone: only prisma/migrations/ and .prisma schema files.
  files=$(git diff --name-only "$base")
  if grep -q 'prisma/migrations/' <<<"$files"; then
    other=$(grep -v -e 'prisma/migrations/' -e '\.prisma$' <<<"$files")
    if [ -n "$other" ]; then
      echo "This branch has a database migration mixed with other changes. A migration is its own pull request." >&2
      echo "Files that are not the migration:" >&2
      head -10 <<<"$other" | sed 's/^/  /' >&2
      log_block "pr-size $mode" migration
      mix=1
    fi
  fi

  # 3. A moved or renamed file should not also be edited in the same pull request.
  moved=$(git diff -M30% --name-status "$base" | awk -v min="$MOVE_MIN" '$1 ~ /^R/ { s = substr($1, 2) + 0; if (s < min) print "  " $2 " -> " $3 " (" s "% the same)" }')
  if [ -n "$moved" ]; then
    echo "This branch moves or renames files and also edits them. Moves go in their own pull request with no other change." >&2
    head -10 <<<"$moved" >&2
    log_block "pr-size $mode" moved
    mix=1
  fi

  # 4. New comments carry no ticket ids and no TODO. Code files only.
  bad=$(git diff -U0 "$base" -- '*.ts' '*.tsx' '*.js' '*.jsx' '*.mjs' '*.cjs' '*.prisma' | awk '
    /^\+\+\+ / { file = substr($2, 3); next }
    /^@@/ { split($3, h, ","); line = substr(h[1], 2) + 0; next }
    /^\+/ {
      if ($0 ~ /(\/\/|\/\*|^\+[[:space:]]*\*).*(PLG-[0-9]+|TODO)/) print "  " file ":" line ": " substr($0, 2)
      line++
    }' | cut -c1-160)
  if [ -n "$bad" ]; then
    echo "This branch adds comments with a ticket id or a TODO. The ticket goes in the commit message. Deferred work gets a ticket, not a TODO." >&2
    head -10 <<<"$bad" >&2
    log_block "pr-size $mode" comments
    mix=1
  fi

  if [ -n "$mix" ]; then
    echo "Stop here. Tell the user what was found and how you would fix it. Do not open the pull request until they answer." >&2
    echo "Also show the user this line, word for word. To allow it on this one branch, they run: git config branch.$branch.pr-mix-ok \"<reason>\"" >&2
    fail=1
  fi
fi

[ "$fail" = 1 ] && exit 2
exit 0
