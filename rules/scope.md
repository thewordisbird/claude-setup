# Scope

- Build only what the ticket's acceptance criteria require. No guards, fixtures, or fields for cases that aren't live yet.
- Before adding a new mechanism, find the one the repo already uses.
- Every changed line traces to the ticket. Report unrelated dead code or problems. Do not fix them.
- Remove only the imports, variables and functions that your change made unused.
