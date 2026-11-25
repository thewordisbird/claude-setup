# Pull requests

## Size
- A pull request is at most 250 changed lines, not counting tests and generated files.
- The plan names each pull request and its expected size before any code is written. Work that will not fit is split into stacked pull requests in the plan, not after.
- If a branch passes 250 lines mid-work, stop and propose a split. Do not trim tests or comments to get under the limit.

## What goes in one pull request
- A database migration is its own pull request: only `prisma/migrations/` and the `.prisma` schema files. It must be safe for the code already running. Add first, use next, remove last.
- Refactors, renames and file moves go alone, with no behaviour change.
- Infrastructure and config (Terraform, HubSpot properties, flags, env vars) land before the code that needs them.
- Dependency upgrades go alone. Adding a package the feature needs is fine.
- New behaviour merges switched off behind a flag. Turning it on is a separate change.
- A change to Temporal workflow code says in the pull request body whether running workflows are affected, and why.
- One ticket per pull request. The title carries the ticket id.
