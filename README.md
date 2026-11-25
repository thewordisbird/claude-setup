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

Each file defines a helper with its own fresh context and a fixed list of tools. Neither one edits files.

- **`verifier`**: runs build, test and lint for every package a branch touched, compares the diff to the plan, and reports. Answers "does it run and match the plan".
- **`reviewer`**: reads the diff cold and reports findings by severity. Answers "is the code right". It reads the rules from the files (`rules/pull-requests.md`, `rules/scope.md`, the repo's `AGENTS.md`) instead of carrying its own copy, and it checks the rules no script can. Every finding must name a concrete case, or it is not a finding.

## The order things run in

1. Plan, with each pull request named and sized
2. Build. The stash guard and the size warning run here.
3. `verifier`
4. `reviewer`
5. `gh pr create`. The gate checks run here.
6. Review on the pull request (CodeRabbit, then a person)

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

## Promoting this to a team repo

Everything here is personal on purpose. Nothing about AI coding process gets committed to a shared repo until the team has agreed a process. This table is the list of what moves, and where, when that happens.

| Today, in this repo | Where it goes when promoted | What has to change |
|---|---|---|
| `rules/pull-requests.md`, `rules/scope.md`, `rules/done.md` | The repo's `.claude/rules/`, or its `AGENTS.md` if teammates use other agents | Scope the Temporal line and the migration line to their paths. Drop anything the team did not agree. |
| `hooks/*.sh` and the `hooks` block in `settings.json` | Scripts in the repo, wired in the repo's `.claude/settings.json` | Point the commands at the repo copy instead of `~/.claude/hooks/`. The plug repo ignores most of `.claude/`, so its `.gitignore` needs an entry. |
| The three gate checks in `pr-size.sh` | Also a check in continuous integration (CI) | A hook only covers Claude Code sessions. CI covers everyone. |
| `agents/verifier.md`, `agents/reviewer.md` | The repo's `.claude/agents/` | Replace the `~/.claude/rules/` paths in the reviewer with the repo's rule files. |
| The body of `agents/reviewer.md` | `REVIEW.md` at the repo root | Only if the team turns on Anthropic's hosted Code Review. See the note below. |
| `skills/` | The repo's `.claude/skills/` | Remove what is personal to my workflow. |
| Ticket plans as Linear documents | To be decided with the team: stay in Linear, or `docs/plans/` in the repo | Six plan files are already on plug's main from before this was settled. |
| `rules/memory.md`, `CLAUDE.md` | Stay personal | Nothing. |
| The `pr-size-ok` and `pr-mix-ok` overrides | Stay local `git config` | Decide who may grant one. |

### Why the review rules live in an agent for now

Checked against the Claude Code docs on 2026-11-25:

- The hosted Code Review on GitHub reads `REVIEW.md` at the repo root, from the base branch.
- The local `/code-review` command does not read `REVIEW.md`. It follows `CLAUDE.md`.
- The docs for `claude-code-action` do not mention `REVIEW.md`.
- Nothing supports a `REVIEW.md` in the home folder.

So a `REVIEW.md` only does something once it is committed to a repo that uses the hosted review. Until then the same content lives in `agents/reviewer.md`.

## Not settled yet

- The 250 line limit and the 90% similarity line are first guesses.
- `verifier` and `reviewer` have not been run on a real ticket.
- Not confirmed that a new session loads `~/.claude/rules/`.
- A guard against editing `.env` files and applied migrations was drafted and left out. No evidence yet that the mistake happens.

## Trying a piece of this

1. Copy the script into your own `~/.claude/hooks/` and make it executable.
2. Copy the matching block from the `hooks` section of `settings.json` into yours.
3. Start a new session.

The hooks need `jq` and `git`. The size hook compares against `origin/main`.

## Status

Started 2026-11-25. Feedback welcome through issues or pull requests.
