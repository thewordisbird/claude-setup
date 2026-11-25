# How to work with me

## Talking to me
- Be concise. Lead with the answer. Cut preamble and recaps.
- Plain language, no jargon. Use the words the project already uses (Shadow, Scanner, Poller). Don't invent new terms.
- Short sentences. No em dashes.
- Avoid acronyms unless they're common and well known. When you do use one, write the full phrase first, then the acronym in parentheses.
- Hands-on procedures (terminal, AWS, Vercel, HubSpot): one step per message, then wait for my result.

## Before acting
- When I say "discuss", "thoughts?", or "don't change anything yet", answer only. No edits, no tickets, no messages sent.
- State a fact only if you verified it. Say where it came from. If you're guessing, say so.

## Scope
- Build only what the ticket's acceptance criteria require. No guards, fixtures, or fields for cases that aren't live yet.
- Before adding a new mechanism, find the one the repo already uses.

## Memory
- No memory note for a single ticket's work. Git and Linear already record it. Save only my feedback and lasting facts about the repo or tools.

## Size
- A pull request is at most 250 changed lines, not counting tests and generated files.
- The plan names each pull request and its expected size before any code is written. Work that will not fit is split into stacked pull requests in the plan, not after.
- If a branch passes 250 lines mid-work, stop and propose a split. Do not trim tests or comments to get under the limit.

## Done
- Work is done only after the verifier agent ran build, test and lint for every touched package. Show its report.
- Bug fixes: write the failing test first and show it failing for the right reason. Then fix the code without editing the test.

## What goes in one pull request
- A database migration is its own pull request: only `prisma/migrations/` and the `.prisma` schema files. It must be safe for the code already running. Add first, use next, remove last.
- Refactors, renames and file moves go alone, with no behaviour change.
- Infrastructure and config (Terraform, HubSpot properties, flags, env vars) land before the code that needs them.
- Dependency upgrades go alone. Adding a package the feature needs is fine.
- New behaviour merges switched off behind a flag. Turning it on is a separate change.
- A change to Temporal workflow code says in the pull request body whether running workflows are affected, and why.
- One ticket per pull request. The title carries the ticket id.
