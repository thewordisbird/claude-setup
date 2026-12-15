---
name: cleanup
description: Wrap up a finished ticket — verify the work is safely pushed, then clean up this session's git worktree and archive the chat in one step. Use when the user says "cleanup", "clean up the worktree", "wrap up this ticket", "archive this chat", "I'm done with this ticket", or invokes /cleanup. This is the end-of-ticket teardown for the pinned-ticket-per-session workflow.
---

# Cleanup — end-of-ticket worktree + session teardown

The user runs one pinned ticket per session in its own git worktree
(`.claude/worktrees/<name>`). When the ticket is done, this skill tears the
session down safely: it confirms nothing will be lost, then archives the session
— which stops the process, removes the worktree, and files the chat under
Archived (reopenable later).

The whole teardown is a single tool: `archive_session` with
`session_id: "self"` cleans up the worktree **and** archives the chat. It always
prompts for confirmation before doing anything. Do NOT try to `git worktree
remove` the current directory manually — you're inside it, and archive_session
handles removal correctly.

## Steps

### 1. Safety pre-flight (do this BEFORE archiving — never skip)

Archiving removes the worktree, so any work not on the remote is gone. Verify all
three, from the worktree root:

```bash
git status --short                 # must be empty (no uncommitted/untracked changes)
git log --oneline @{u}..HEAD       # must be empty (no unpushed commits)
git rev-parse --abbrev-ref HEAD    # note the branch, for the PR check
```

Then confirm the branch has an open PR (work is captured on GitHub):

```bash
gh pr view --json url,state,title 2>/dev/null
```

**If anything is unsafe** — dirty tree, unpushed commits, or no PR — STOP. Report
exactly what's outstanding and ask whether to push/commit/open-a-PR first, or to
archive anyway (`discard`). Never archive over uncommitted or unpushed work
without the user explicitly saying so.

If a change is `untracked` files that are clearly throwaway (scratch verify
scripts, temp output), point them out but treat them as safe to discard.

### 2. Drop the ticket's memory notes

In the memory folder, find notes about this ticket (file name or body names the
ticket id). For each one:

- A lasting fact about the repo or tools goes into a `reference_` note (update
  an existing one if it covers the topic).
- Then delete the ticket note and its line in `MEMORY.md`.

Keep a note only if it tracks work that is still open after this ticket. Say in
one line what was deleted and what was kept.

### 3. Archive (cleans up worktree + files the chat)

Once the pre-flight passes, call:

- `mcp__ccd_session_mgmt__archive_session` with `session_id: "self"` and a short
  `reason` (e.g. `"PLG-1289 done — PR #1426 open"`).

This prompts the user to confirm; on approval the worktree is removed, the
process stops, and the conversation ends. The session stays reopenable from the
Archived list.

## Notes

- Report the pre-flight result (branch, PR URL, clean/pushed status) in one or
  two lines before archiving, so the user sees what they're confirming.
- If the user asks to clean up but keep the chat open, use `ExitWorktree` with
  `action: "remove"` instead (only works on worktrees this session created via
  EnterWorktree; it's a no-op otherwise) — do not archive.
- If the user finds themselves running this after every merged PR, mention the
  **"Auto-archive on PR close"** preference in Settings as a hands-off
  alternative.
