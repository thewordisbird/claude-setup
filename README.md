# Claude Code setup

A Claude Code setup that makes Claude write code more consistently. Rules say what to do. Scripts check the rules that a script can check.

This repo is one person's `~/.claude` folder. Some files are personal. "Use this setup" says which files to copy and which to write yourself.

## What is here

| Path | What it is |
|---|---|
| `CLAUDE.md` | How Claude talks to the user and when it must not act. Personal. |
| `rules/` | Standing rules, one topic per file. Claude Code loads all of them in every session. |
| `settings.json` | Claude Code settings. The `hooks` block says which scripts run and when. The other keys are personal. |
| `hooks/` | Shell scripts that Claude Code runs before or after a tool call |
| `agents/` | Helper agents. Each one has a fresh context and a fixed list of tools. |
| `skills/` | Procedures that Claude follows when a task calls for them |

`.gitignore` keeps all other files in `~/.claude` out of the repo: transcripts, memory, caches, credentials.

## Use this setup

Do not clone into `~/.claude`. You already have that folder, and it holds your own state.

1. Clone to a different folder.

   ```bash
   gh repo clone thewordisbird/claude-setup ~/claude-setup
   ```

2. Copy the rules, hooks and agents. A file with the same name in your folder is replaced.

   ```bash
   cp -R ~/claude-setup/rules ~/claude-setup/hooks ~/claude-setup/agents ~/.claude/
   ```

3. Open `~/claude-setup/settings.json`. Copy the `PreToolUse` and `PostToolUse` entries from its `hooks` block into the `hooks` block of your own `~/.claude/settings.json`. Do not copy the full file.
4. Write your own `~/.claude/CLAUDE.md`. Use the one here as an example.
5. Copy the skills that you want from `skills/` into `~/.claude/skills/`.
6. Start a new session. Ask Claude to run `git stash`. The stash guard blocks the command.

To get later changes, run `git pull` in `~/claude-setup` and copy the files again.

The hooks need `jq` and `git`. The size hook compares the branch with `origin/main`.

### Change these for yourself

| File | What to change |
|---|---|
| `rules/loop.md` | The "My word" list. It names the actions that need approval each time. |
| `rules/memory.md` | Delete it if you want a different memory policy. |
| `skills/start-ticket`, `cleanup`, `review-stack` | They use Linear and the tools of the Claude desktop app. |
| `skills/export-traces` | It reads `~/.claude/traces/allow`. Put one folder path on each line. |

These parts fit the plug repo and not other repos: the Prisma, Temporal, Terraform and HubSpot lines in `rules/pull-requests.md`, all of `rules/sentry.md`, and the `PLG-` pattern in `hooks/pr-size.sh`.

## Rules, skills, hooks and agents

| | What it is | When Claude sees it | How it holds |
|---|---|---|---|
| **Rule** | A standing statement, such as "a migration is its own pull request" | Every session | Claude reads it and usually obeys |
| **Skill** | A procedure with steps, such as "how to start a ticket" | When the task calls for it | Claude follows the steps |
| **Hook** | A script | Never. Claude Code runs it. | Enforced every time |
| **Agent** | A helper with its own context | When Claude starts it | It reports. It does not edit. |

- "Always" or "never" is a rule.
- "When I ask for X, do these steps" is a skill.
- "This must never be skipped" is a hook.

A rule becomes a hook when the same mistake occurs twice and a script can check it.

## Hooks

Claude Code runs the hooks, not the model. The model cannot skip them. A hook reads a JSON description of the tool call on standard input. Exit code 0 lets the call continue. Exit code 2 blocks the call and gives the printed message to the model.

| Hook | Runs | What it does |
|---|---|---|
| `guard-bash.sh` | Before each shell command | Blocks `git stash` and `git stash pop` without a tag. All worktrees share one stash, so one session can take the changes of a different session. |
| `pr-size.sh warn` | After each file edit | Stops Claude when the branch is over 250 changed lines. A block at the pull request comes after the code exists. |
| `pr-size.sh gate` | Before `gh pr create` and `git push` | Blocks the command if one of the four checks fails |

The four checks at the gate:

1. **Size.** At most 250 changed lines, added plus deleted. Comments count. Tests, the lockfile, snapshots and generated code do not count.
2. **Migration alone.** A diff that touches `prisma/migrations/` touches only that folder and `.prisma` schema files.
3. **Moved and edited.** A moved or renamed file stays at least 90% the same.
4. **Comments.** An added comment in a code file has no ticket id and no `TODO`.

Each block adds one line to `~/.claude/traces/hook-blocks.log`: time, session, hook, check, branch, folder. `log-block.sh` writes the line.

### Let one branch through

A hook that blocks prints the command for that branch.

```bash
git config branch.<branch>.pr-size-ok "<reason>"
```

```bash
git config branch.<branch>.pr-mix-ok "<reason>"
```

The first command covers the size check. The second covers the migration, moved-and-edited and comment checks.

## Agents

- **`consultant`**: challenges a plan before code is written. It checks the plan's facts against the code.
- **`verifier`**: runs build, test and lint for each package that a branch touched, and reports pass or fail.
- **`reviewer`**: reads the diff and reports findings by severity. It reads the rules from the rule files, so it has no copy that can go out of date. A finding must name a concrete case.

## The order things run in

1. Plan. The plan names each pull request and its size.
2. `consultant`, for single-ticket work
3. Build. The stash guard and the size warning run here.
4. `verifier`
5. `reviewer`, then fixes, at most two rounds
6. `git push` and `gh pr create`. The gate checks run here.
7. Review on the pull request. A merge needs the user's word.

`rules/loop.md` and `rules/done.md` hold the full rules for this loop.

## Skills

- **`start-ticket`**: attach a session to a Linear ticket, go to its branch, load its plan.
- **`create-ticket`**: create a Linear ticket for planned work, a fix, or deferred work.
- **`review-stack`**: set up multi-ticket work as stacked pull requests and go through the review.
- **`cleanup`**: end of ticket. Check that the work is pushed, delete the ticket's memory notes, remove the worktree, archive the chat.
- **`no-trace`**: keep the current session out of trace exports.
- **`export-traces`**: copy recent session transcripts to a local folder for evaluation.

## Traces

Claude Code writes each session to `~/.claude/projects/` on your machine. A trace is a copy of one of those files, kept for evaluation. The copy is a separate step that you run, so you can leave a session out at any time.

- **Allow list.** `~/.claude/traces/allow` holds one folder path on each line. The export lists only sessions that started below those folders.
- **Skip file.** `/no-trace` adds the current session id to `~/.claude/traces/skip`. The export does not list those sessions.
- **Read, then copy.** The export prints the date, id, folder and title of each session, then asks.

Copies go to `~/.claude/traces/export`. A copy holds all text of the session. The `traces/` folder is not in this repo. Do not upload it.

The allow list is not sufficient. Sessions about hiring or meeting notes also start in work folders. Read the list before you say yes.

## How to tell it is working

**Pull request size.** The share of your merged commits at or below 250 changed lines. Run this in the work repo.

```bash
git log origin/main --author="$(git config user.name)" -60 --pretty='format:@%h' --numstat -- . \
  ':(exclude)pnpm-lock.yaml' ':(exclude,glob)**/*.snap' ':(exclude,glob)**/generated/**' \
  ':(exclude,glob)**/*.test.*' ':(exclude,glob)**/*.spec.*' ':(exclude,glob)**/__tests__/**' ':(exclude,glob)**/tests/**' \
  | awk '/^@/ { if (seen) print n; n = 0; seen = 1; next } NF == 3 && $1 != "-" { n += $1 + $2 } END { print n }' \
  | sort -n | awk '{ a[NR] = $1; if ($1 <= 250) u++ } END { print "commits: " NR "  under 250: " u "  median: " a[int((NR + 1) / 2)] "  largest: " a[NR] }'
```

**Overrides.** Many overrides show that the limit is wrong or that the plans do not split the work.

```bash
git config --get-regexp 'branch\..*\.pr-(size|mix)-ok'
```

**Blocks.** The size check runs after each edit, so one branch writes many lines. This command counts branches.

```bash
cut -f3,4,5 ~/.claude/traces/hook-blocks.log | sort -u | cut -f1,2 | sort | uniq -c
```

**Repeated corrections.** A correction that you make twice shows a rule that does not hold. Make it a hook, or write the rule again.

## Moving this to a team repo

No file here is in a team repo. This table shows where each part goes when a team agrees a process.

| In this repo | Where it goes | What changes |
|---|---|---|
| `rules/pull-requests.md`, `scope.md`, `comments.md`, `docs.md`, `done.md` | The repo's `.claude/rules/`, or its `AGENTS.md` | Remove the lines that the team did not agree |
| `hooks/` and the `hooks` block | Scripts in the repo and the repo's `.claude/settings.json` | Point the commands at the repo copy |
| The four gate checks | Also a check in continuous integration (CI) | A hook covers only Claude Code sessions |
| `agents/` | The repo's `.claude/agents/` | Replace the `~/.claude/rules/` paths with the repo's rule files |
| `skills/` | The repo's `.claude/skills/` | Remove the personal steps |
| `CLAUDE.md`, `rules/memory.md`, `rules/loop.md` | Stay personal | No change |

The review rules are in `agents/reviewer.md` and not in a `REVIEW.md` file. The local `/code-review` command does not read `REVIEW.md`. Only the hosted Code Review on GitHub reads it, from the repo root.
