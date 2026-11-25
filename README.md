# Claude Code setup

My personal Claude Code setup. This repo is my `~/.claude` folder, tracked so I can see how it changes and share it for feedback.

The goal is to make Claude write code more consistently, with rules a script can check, so that one day the same setup can run with less supervision.

## What is here

| Path | What it is |
|---|---|
| `CLAUDE.md` | Loaded into every session: how to talk to me and when not to act |
| `rules/` | Standing rules, one topic per file, also loaded into every session: scope, pull requests, done, memory |
| `settings.json` | Claude Code settings, including which hooks run and when |
| `hooks/` | Shell scripts Claude Code runs before or after a tool call |
| `agents/` | Helper agents with their own context |
| `skills/` | Step by step procedures Claude follows when asked |

Everything else in `~/.claude` (transcripts, memory, caches, credentials) is ignored on purpose. See `.gitignore`.

## Rules, skills and hooks

Three ways to tell Claude what to do. They differ in when Claude sees them and how firmly they hold.

| | What it is | When Claude sees it | How it holds |
|---|---|---|---|
| **Rule** | A standing statement, such as "a migration is its own pull request" | Every session | Claude reads it and usually obeys |
| **Skill** | A procedure with steps, such as "how to start a ticket" | Only when the task calls for it | Claude reads it then and follows the steps |
| **Hook** | A script | Never. Claude Code runs it | Enforced every time |

A quick test for where something belongs:

- "Always" or "never" is a rule.
- "When I ask for X, do these steps" is a skill.
- "This must never be skipped" is a hook.

The rules here are `CLAUDE.md` and the files in `rules/`. None is scoped to a path, so all of them load at the start of every session. A rule moves up to a hook when the same mistake happens twice and a script can check it.

## Hooks

Hooks are run by Claude Code itself, not by the model. The model cannot skip them. A hook reads a small JSON description of the tool call on standard input. Exit code 0 means carry on. Exit code 2 blocks the call and hands the printed message to the model.

| Hook | Runs | What it does |
|---|---|---|
| `guard-bash.sh` | Before every shell command | Blocks a bare `git stash` or `git stash pop`. The stash is shared across worktrees, so one session can pop another's changes. |
| `pr-size.sh warn` | After every file edit | Stops Claude once the branch passes 250 changed lines against main |
| `pr-size.sh gate` | Before `gh pr create` | Blocks the pull request if any of the three checks below fail |

The three checks at the gate:

1. **Size.** At most 250 changed lines (added plus deleted). Tests, the lockfile, snapshots and generated code are not counted.
2. **Migration alone.** A diff that touches `prisma/migrations/` may only touch that and `.prisma` schema files.
3. **Moved and edited.** A file that is moved or renamed must stay at least 90% the same. Moves go in their own pull request.

### Letting one branch through

When a hook blocks, it prints the exact command. For reference:

```bash
git config branch.<branch>.pr-size-ok "<reason>"
```

```bash
git config branch.<branch>.pr-mix-ok "<reason>"
```

The first covers the size check. The second covers the migration and moved-and-edited checks.

## Agents

- **`verifier`**: runs build, test and lint for every package a branch touched, compares the diff to the plan, and reports. It never edits files. It runs in a fresh context so it does not share the assumptions of the session that wrote the code.

## Skills

- **`start-ticket`**: pin a session to a Linear ticket, get onto its branch, load its plan.
- **`cleanup`**: end of ticket. Check the work is pushed, drop the ticket's memory notes, remove the worktree, archive the chat.
- **`create-deferred-ticket`**: file a ticket for work that is being put off.
- **`review-stack`**: set up multi ticket work as stacked pull requests and walk through the review.

## Rules in `rules/pull-requests.md` that no script checks yet

- Refactors with no file move still go alone, with no behaviour change.
- Infrastructure and config land before the code that needs them.
- Dependency upgrades go alone.
- New behaviour merges switched off behind a flag.
- A change to Temporal workflow code says whether running workflows are affected.
- One ticket per pull request.

A rule earns a script when the same mistake happens twice.

## Trying a piece of this

1. Copy the script into your own `~/.claude/hooks/` and make it executable.
2. Copy the matching block from the `hooks` section of `settings.json` into yours.
3. Start a new session.

The hooks need `jq` and `git`. The size hook compares against `origin/main`.

## Status

Started 2026-11-25. The thresholds (250 lines, 90% similarity) are first guesses and will change. Feedback welcome through issues or pull requests.
