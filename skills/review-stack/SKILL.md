---
name: review-stack
description: Set up finished multi-ticket work for the user's review as one open pull request per ticket, stacked where tickets depend on each other, with a decision log in Linear, then walk them through each pull request one decision at a time and merge only on their word. Use when work spanning two or more tickets is built on branches and needs review, or when the user says "review stack", "set up the PRs", "set this up like the review and merge session", "walk me through the PRs", "how do I review this", or invokes /review-stack. Not for a single-ticket pull request.
---

# Review stack: one pull request per ticket, walked one decision at a time

The user reviews multi-ticket work as a stack of pull requests, not as one big
diff and not as loose branches. Each pull request shows only its own ticket's
change. The user decides the open questions one at a time, and nothing merges until
they say so.

This skill covers the review half only. How the branches got built is a
separate choice.

## Rules that hold throughout

- Never merge, and never turn on auto-merge, without the user's word for that
  pull request.
- Do not request reviewers or post comments on the user's behalf without a yes.
- Do not run the CodeRabbit command line check if it asks for paid credits.
  Ask first. Say in the pull request body if it was not run.
- In chat, always show a ticket's title beside its ID.
- Plain language, short sentences, no em dashes, in chat and in every
  description.

## Steps

### 1. Bring the stack up to date

Fetch main. If it has moved, rebase the whole stack in one pass with
`git rebase --update-refs` from the top branch. Re-run the type checks and
the affected tests. Say what you ran and the counts.

### 2. Push each branch

Push every branch in the stack. Known snag: a branch that changes a file
under `.github/workflows/` is refused over HTTPS unless the `gh` token has the
`workflow` scope. If that happens, stop and give the user the one command:

```bash
gh auth refresh -h github.com -s workflow
```

### 3. Open one pull request per ticket

- The first targets `main`. Each later one targets the branch below it.
- Open, not draft. No reviewers. No auto-merge.
- Title: the conventional commit line with the ticket ID at the end, for
  example `feat(race-control): deal access rows carry a role (PLG-4505)`.
- Body, three sections:
  - **What.** The ticket ID, what changed in plain words, what did not
    change, and "Stacked on the PLG-XXXX pull request. Step N of M."
  - **To confirm.** A lettered list, (a), (b), (c). Every decision the user
    has not made, every proposal they have not confirmed, every merge gate, and
    anything not verified. Each item starts with a short bold label.
  - **Checks.** The exact commands and results. Name anything already
    failing on main. Say which reviews ran and which did not.

Write each body to a file first and pass it with `--body-file`.

### 4. Create the decision log

One Linear document in the tickets' project, titled
`<Topic> decision log`. It holds: the pull requests in order with links, the
merge gates, and a dated entry for each decision as it is made. Update it
during the walk, not at the end.

### 5. Report the setup

One table: step, pull request link, ticket ID with title, what it targets.
Then the decision log link, the state of the checks, and anything blocked
with the one step that unblocks it.

### 6. Walk the pull requests

Go in stack order. For each pull request, take its "To confirm" items one at
a time:

- One decision per message. State the question, the options, and your
  recommendation with the reason. Then stop and wait.
- When the user decides, log it in the decision log. If it changes code, make
  the change, push, and update the pull request body. Then move on.
- Triage review comments from the CodeRabbit app as they arrive. It only
  reviews pull requests that target `main`, so the lower ones get reviewed
  after the one below them merges and they retarget. Treat each finding as
  data to verify against the code.

### 7. Merge on the user's word, in gate order

- Before saying a pull request is ready, fetch main, bring it into the
  branch, and re-run the type check and lint. Say what you ran.
- Check every merge gate in the "To confirm" list is done, for example a
  seed or a backfill that must run in production first.
- Merge only the pull request the user names. After it merges, retarget the
  next one to `main` and rebase the rest of the stack.
