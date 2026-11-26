# Claude Code setup

My personal Claude Code setup. This repo is my `~/.claude` folder, tracked so I can see how it changes and share it for feedback.

The goal is to make Claude write code more consistently, with rules a script can check, so that one day the same setup can run with less supervision.

## What is here

| Path | What it is |
|---|---|
| `CLAUDE.md` | Loaded into every session: how to talk to me and when not to act |
| `rules/` | Standing rules, one topic per file, also loaded into every session: scope, pull requests, comments, done, memory |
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
| `pr-size.sh gate` | Before `gh pr create` | Blocks the pull request if any of the four checks below fail |

The four checks at the gate:

1. **Size.** At most 250 changed lines (added plus deleted). Tests, the lockfile, snapshots and generated code are not counted.
2. **Migration alone.** A diff that touches `prisma/migrations/` may only touch that and `.prisma` schema files.
3. **Moved and edited.** A file that is moved or renamed must stay at least 90% the same. Moves go in their own pull request.
4. **Comments.** No added comment in a code file may contain a ticket id or a `TODO`. Strings and existing comments are left alone.

### Letting one branch through

When a hook blocks, it prints the exact command. For reference:

```bash
git config branch.<branch>.pr-size-ok "<reason>"
```

```bash
git config branch.<branch>.pr-mix-ok "<reason>"
```

The first covers the size check. The second covers the migration, moved-and-edited and comment checks.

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
- **`no-trace`**: keep the current session out of trace exports.
- **`export-traces`**: copy recent session transcripts to a local folder for evaluation. Only runs when I ask.

## Traces

Claude Code already writes every session to `~/.claude/projects/` on this machine. A trace is a copy of one of those files, set aside for evaluation. Copying is a separate step that I run, so a session can be left out before, during or after it.

- **Off unless installed.** Nothing is copied until `export-traces` is run.
- **Allow list.** `~/.claude/traces/allow` holds one folder path per line. Only sessions started under those folders are listed.
- **Skip file.** `/no-trace` adds the current session id to `~/.claude/traces/skip`. The export never lists those.
- **Look before copying.** The export prints date, id, folder and title for each session, then asks.

Copies go to `~/.claude/traces/export`. They hold everything said in a session. The whole `traces/` folder is outside this repo and is not uploaded anywhere.

The allow list is not enough on its own. Sessions about hiring or meeting notes also start in work folders, so read the list before saying yes.

## Rules in `rules/pull-requests.md` that no script checks yet

- Refactors with no file move still go alone, with no behaviour change.
- Infrastructure and config land before the code that needs them.
- Dependency upgrades go alone.
- New behaviour merges switched off behind a flag.
- A change to Temporal workflow code says whether running workflows are affected.
- One ticket per pull request.

A rule earns a script when the same mistake happens twice.

## How to tell it is working

Four things to watch. Check them every couple of weeks.

**1. Pull request size.** The share of my merged commits at or under 250 changed lines, counted the way the hook counts.

| Date | Last 60 commits on main | At or under 250 | Median | Largest |
|---|---|---|---|---|
| 2026-11-25 (before the hooks) | 60 | 47 (78%) | 69 | 1,520 |

Working looks like: the share goes up and the largest comes down. Run this from the repo to get a new row:

```bash
git log origin/main --author="$(git config user.name)" -60 --pretty='format:@%h' --numstat -- . \
  ':(exclude)pnpm-lock.yaml' ':(exclude,glob)**/*.snap' ':(exclude,glob)**/generated/**' \
  ':(exclude,glob)**/*.test.*' ':(exclude,glob)**/*.spec.*' ':(exclude,glob)**/__tests__/**' ':(exclude,glob)**/tests/**' \
  | awk '/^@/ { if (seen) print n; n = 0; seen = 1; next } NF == 3 && $1 != "-" { n += $1 + $2 } END { print n }' \
  | sort -n | awk '{ a[NR] = $1; if ($1 <= 250) u++ } END { print "commits: " NR "  under 250: " u "  median: " a[int((NR + 1) / 2)] "  largest: " a[NR] }'
```

**2. Overrides.** Every time a branch is let through, it leaves a line in git config. Many overrides means the limit is wrong or the plans are not splitting work.

```bash
git config --get-regexp 'branch\..*\.pr-(size|mix)-ok'
```

**3. What the pull request review still finds.** After `verifier` and `reviewer` have run locally, count the real problems CodeRabbit or a person finds on the pull request. Working looks like: that number falls. If it does not, the local review is not earning its place. Nothing counts this yet. It is a note per pull request for now.

**4. Repeated corrections.** Each time I correct Claude on something I have corrected before, that is a rule that is not holding. It should become a hook, or the rule should be rewritten. Working looks like: this gets rare.

**5. How often the hooks block.** Each block adds a line to `~/.claude/traces/hook-blocks.log`: time, session, hook, check, branch, folder. The size check runs after every edit, so one branch over the limit writes many lines. Count branches, not lines.

```bash
cut -f3,4,5 ~/.claude/traces/hook-blocks.log | sort -u | cut -f1,2 | sort | uniq -c
```

## Decision log

What was decided, and why. Newest at the bottom. Things tried and dropped belong here too.

| Date | Decision | Why |
|---|---|---|
| 2026-11-25 | Start with hooks and a verifier agent, not more written rules | A rule is advice. A hook runs every time. |
| 2026-11-25 | Pull request limit of 250 changed lines | 13 of my last 60 commits were over, up to 1,520 lines. Those are the ones I do not review critically. |
| 2026-11-25 | Count comments toward the limit; do not count tests | Comments cost review attention too. Counting tests would push Claude to write fewer. |
| 2026-11-25 | Check size after every edit as well as at the pull request | A block at the pull request arrives after the code exists. |
| 2026-11-25 | Dropped: lint after every edit | 5 to 6 seconds per file, passed a deliberately sloppy file, and only worked in six packages. The verifier runs lint once instead. |
| 2026-11-25 | Keep the guard on bare `git stash` | About 24 bare stash or pop calls in 60 days of sessions. The stash is shared across worktrees. |
| 2026-11-25 | Dropped: guard against `pnpm install` inside a package | No clear case found in 60 days of sessions, and the draft blocked legitimate installs at a worktree root. |
| 2026-11-25 | Left out: guard against editing `.env` files and applied migrations | Not checked whether the mistake happens. Add it if it does, twice. |
| 2026-11-25 | Migration alone, and moved-and-edited, checked at the pull request gate | Both are yes or no checks on a diff. The 90% similarity line leaves room for import path fixes after a move. |
| 2026-11-25 | No memory notes for a single ticket's work; `cleanup` deletes them | The memory index only loads 200 lines and had 219. Finished work is already in git and Linear. Swept 225 notes down to 157. |
| 2026-11-25 | Ticket plans stay as Linear documents; retired the `hauler-linear-plan` skill | Committing plans to the repo is a process change the team has not agreed. |
| 2026-11-25 | Nothing about AI coding process is committed to a team repo yet | Wait until a process is written down and the team agrees. |
| 2026-11-25 | Track `~/.claude` itself as this repo, with an allowlist | No copies or install step. Memory and transcripts stay out because they hold personal details. |
| 2026-11-25 | Split rules into `rules/`, one topic per file, none path scoped | Per-topic history and easier sharing. Unscoped because a scoped rule is absent during planning. |
| 2026-11-25 | Review rules live in a `reviewer` agent, not a `REVIEW.md` | The local `/code-review` does not read `REVIEW.md`. Only the hosted review does, from a committed file. |
| 2026-11-25 | The reviewer reads rules from the files, not its own copy | A copy would drift. |
| 2026-11-25 | The stash guard only matches where a command can start | It blocked a command that was only writing the words into this README. |
| 2026-11-25 | Comments: none by default; a why goes in a test first, a comment second, the commit message always | About 16% of source lines in plug are comments and 2,820 comment lines name a ticket. Agents treat a stale comment as true and copy the style they see. |
| 2026-11-25 | No ticket ids or TODO in new comments, checked at the gate | Git blame already links a line to its ticket and never goes stale. A TODO is a deferral with no owner. |
| 2026-11-25 | Doc blocks stay allowed on exported functions | They help an agent choose a function when they say what the signature does not. |
| 2026-11-25 | Not doing: a required marker on allowed comments, a comment writing skill, a bulk strip of old comments | Tighten when a problem shows up. A skill is not loaded while editing. A bulk strip is a diff nobody reviews. |
| 2026-11-25 | Hooks write a local line each time they block | Without it there was no way to tell how often a check fires. |
| 2026-11-25 | Traces are copied later by a script, not sent live | A live feed cannot be taken back. A later copy lets a person leave a session out at any point. |
| 2026-11-25 | Trace copies stay on this machine for now | Decide where they go after reading a few exports. |

## Promoting this to a team repo

Everything here is personal on purpose. Nothing about AI coding process gets committed to a shared repo until the team has agreed a process. This table is the list of what moves, and where, when that happens.

| Today, in this repo | Where it goes when promoted | What has to change |
|---|---|---|
| `rules/pull-requests.md`, `rules/scope.md`, `rules/comments.md`, `rules/done.md` | The repo's `.claude/rules/`, or its `AGENTS.md` if teammates use other agents | Scope the Temporal line and the migration line to their paths. Drop anything the team did not agree. |
| `hooks/*.sh` and the `hooks` block in `settings.json` | Scripts in the repo, wired in the repo's `.claude/settings.json` | Point the commands at the repo copy instead of `~/.claude/hooks/`. The plug repo ignores most of `.claude/`, so its `.gitignore` needs an entry. |
| The four gate checks in `pr-size.sh` | Also a check in continuous integration (CI) | A hook only covers Claude Code sessions. CI covers everyone. |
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
- Where trace copies go for evaluation, and what the evaluation is.
- `/no-trace` reads the session id from `CLAUDE_CODE_SESSION_ID`. Checked in the desktop app only, not in the terminal.
- The export does not copy subagent transcripts.

## Trying a piece of this

1. Copy the script and `log-block.sh` into your own `~/.claude/hooks/` and make them executable.
2. Copy the matching block from the `hooks` section of `settings.json` into yours.
3. Start a new session.

The hooks need `jq` and `git`. The size hook compares against `origin/main`.

## Status

Started 2026-11-25. Feedback welcome through issues or pull requests.
