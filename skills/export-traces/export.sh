#!/bin/bash
# Copies session transcripts to ~/.claude/traces/export for later evaluation. Nothing leaves this machine.
#   export.sh [--days N] [--yes]
# Lists what it would copy, then asks. --yes copies without asking. Default: sessions changed in the last 7 days.
# Takes a session only if its folder is under a path in ~/.claude/traces/allow (one path per line)
# and its id is not in ~/.claude/traces/skip (written by /no-trace).
days=7; yes=
while [ $# -gt 0 ]; do
  case $1 in
    --days) days=$2; shift 2 ;;
    --yes) yes=1; shift ;;
    *) echo "usage: export.sh [--days N] [--yes]" >&2; exit 1 ;;
  esac
done

tr="$HOME/.claude/traces"; allow="$tr/allow"; skip="$tr/skip"; out="$tr/export"
if [ ! -s "$allow" ]; then
  echo "No allow list. Put one folder path per line in $allow, for example: $HOME/code/plug" >&2
  exit 1
fi

allowed() {
  local p
  while IFS= read -r p; do
    [ -z "$p" ] && continue
    case $1 in "$p" | "$p"/*) return 0 ;; esac
  done <"$allow"
  return 1
}

todo=(); skipped=0
while IFS= read -r f; do
  id=$(basename "$f" .jsonl)
  cwd=$(grep -m1 -o '"cwd":"[^"]*"' "$f" | cut -d'"' -f4)
  [ -n "$cwd" ] && allowed "$cwd" || continue
  if grep -qx "$id" "$skip" 2>/dev/null; then skipped=$((skipped + 1)); continue; fi
  [ -e "$out/$id.jsonl" ] && [ ! "$f" -nt "$out/$id.jsonl" ] && continue
  title=$(grep '"type":"custom-title"' "$f" | tail -1 | jq -r '.customTitle // empty' 2>/dev/null)
  printf '%s  %s  %-40.40s  %s\n' "$(date -r "$f" +%Y-%m-%d)" "${id:0:8}" "$(basename "$cwd")" "${title:-(no title)}"
  todo+=("$f")
done < <(find "$HOME/.claude/projects/" -maxdepth 2 -name '*.jsonl' -mtime "-$days" | sort)

echo "${#todo[@]} to copy. $skipped left out by /no-trace."
[ ${#todo[@]} -eq 0 ] && exit 0

if [ -z "$yes" ]; then
  if [ -t 0 ]; then
    read -r -p "Copy these to $out? [y/N] " a
    [ "$a" = y ] || { echo "Nothing copied."; exit 0; }
  else
    echo "Nothing copied. Run again with --yes to copy."
    exit 0
  fi
fi

mkdir -p "$out"
for f in "${todo[@]}"; do cp -p "$f" "$out/"; done
echo "Copied ${#todo[@]} to $out."
