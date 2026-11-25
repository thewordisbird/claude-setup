# Comments

- Default to no comment. Names and types say what the code does.
- A why goes in a test first, when a test can hold it. A comment is for a why that cannot be tested: a constraint, a vendor quirk, a choice that looks wrong.
- The commit message always carries the reason for the change and the ticket.
- Write comments in the present tense, about the code as it is. No history.
- No ticket ids, pull request numbers, dates, or names in comments.
- No TODO comments. Deferred work gets a ticket.
- Doc blocks are fine on exported functions. Say what it is for and what a caller must know. Do not restate parameter names and types.
- When you change code, fix or delete the comments around it in the same change.
