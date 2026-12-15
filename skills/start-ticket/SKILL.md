---
name: start-ticket
description: Pin this session to a Linear ticket and set up its branch. Use when the user starts a session with "let's work on PLG-XXXX", "work on PLG-XXXX", "start PLG-XXXX", "pick up PLG-XXXX", or otherwise names a Linear ticket as the session's work. Fetches the ticket, checks out the ticket's Linear git branch in this session's worktree, and pulls the attached plan document into context when one exists. Session-start counterpart to /cleanup in the pinned-ticket-per-session workflow.
---

# Start ticket: pin a session to a Linear ticket

The user runs one pinned ticket per session in its own git worktree
(`.claude/worktrees/<name>`). This skill boots that session: fetch the ticket,
get the worktree onto the ticket's own git branch (the `gitBranchName` Linear
generated, so commits and PRs auto-link back to the ticket), load the plan
if the ticket has one, then start work. `/cleanup` is the matching teardown.

## Steps

### 1. Fetch the ticket

`get_issue` with the identifier (e.g. `PLG-1234`). You need:

- `gitBranchName`, the branch this session must end up on
  (e.g. `<name>/plg-1234-some-slug`)
- title, description, `status`, `project`
- `documents`, attached Linear docs; a plan doc is titled `Plan: <ID> — <slug>`

### 2. Get onto the ticket's branch

Goal state: the session's worktree has `gitBranchName` checked out. Never
invent a branch name; always use Linear's. Establish the facts first:

```bash
git fetch origin
git rev-parse --abbrev-ref HEAD
git worktree list
git rev-parse --verify --quiet origin/<branch>   # non-empty = branch exists on remote
```

Then handle whichever case applies:

- **Branch already checked out in another worktree.** Stop and tell the user;
  that ticket already has a live worktree. Offer to switch this session into it
  (`EnterWorktree` with `path`) or leave it to the other session.
- **Branch exists on origin** (resuming earlier work): from the current
  worktree run `git switch <branch>` (DWIM creates the local tracking branch).
  If the switch fails on uncommitted changes, stop and ask. After switching,
  delete the session's auto-created `claude/...` branch if it has no commits of
  its own.
- **Branch doesn't exist yet and the session is in its auto-created worktree**
  (current branch looks like `claude/...` with no commits beyond origin/main):
  rename in place with `git branch -m <branch>`. This is the common case, is
  safe with uncommitted changes, and keeps the base the worktree was cut from.
- **Not in a worktree** (session sitting in the main checkout): create one and
  enter it.

  ```bash
  git worktree add -b <branch> .claude/worktrees/<dir> origin/main
  ```

  Use `git worktree add .claude/worktrees/<dir> <branch>` instead when the
  branch already exists. `<dir>` is the branch's final path segment (the part
  after `<name>/`). Then `EnterWorktree` with `path` to move the session in.
- **Current branch is a different ticket's branch with work on it.** Don't
  touch it; stop and ask. The user probably wants a fresh session.

First push later uses `git push -u origin <branch>`.

### 3. Pull the plan doc into context (if any)

Not every ticket has one; check `documents` from step 1.

- If there's a plan doc (`Plan: <ID> — ...`), `get_document` it and read it
  fully before planning or writing code. It's the implementation plan and the
  persistent source of truth. When the plan changes, push the update back with
  `save_document`.
- A few tickets also have a plan committed at `docs/plans/<ID>-<slug>/plan.md`.
  Read it if it exists. Do not create or commit new plan files in the repo.
- Read any other attached docs whose titles look relevant (design docs, specs).
- No documents: work from the description alone; that's normal.

### 4. Housekeeping

- If the ticket isn't started yet (statusType `backlog`/`unstarted`), move it
  to In Progress with `save_issue`.
- Set the session title to `<ID>: <ticket title>` via
  `mcp__ccd_session_mgmt__set_session_title` so the session list reads like a
  ticket board.

### 5. Work the ticket

Report a one-line boot summary (ticket, branch, plan found or not), then
proceed with the standard flow: plan the ticket as small independently
reviewable commits, implement one commit's worth, then STOP without committing
so the user can review the diff in their editor. Commit only on explicit go-ahead,
one sub-step at a time. Teardown when the ticket is done is `/cleanup`, not
this skill.
