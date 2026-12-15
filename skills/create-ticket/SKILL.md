---
name: create-ticket
description: Create a Linear ticket in the user's format. Use for every new Linear ticket: planned work, a fix, a "No code" task, and deferred work ("ticket this for later", "defer this", "file a follow-up ticket", a review finding or cut scope that is put off). Covers when a ticket is right, the duplicate check, placement, the title, the description, agent notes, and when a plan document is needed.
---

# Create a ticket

A ticket is read by two readers. A person reads the description to decide and to
review. A fresh agent session reads the agent notes to start the work. Write for
both, and keep each part short.

## 1. Is a ticket right now?

- **Deferred work always gets a ticket, in the same session.** A deferral with no
  ticket is a silent drop.
- **Planned work gets tickets only for the milestone the project is in.** A later
  milestone stays one line on the project. A ticket written early is out of date
  when the work starts.
- **A problem with no measured fact gets a measurement ticket first**, not a fix.
- A new ticket under a parent needs the user's word each time.

## 2. Before you create it

1. **Search for a duplicate** with `list_issues` (two or three key words). If one
   exists, update it or link it. Do not create a second ticket.
2. **Pick the placement**, in this order:
   - The user said where it goes: that wins.
   - Deferred from the ticket in work (hardening, cut scope, a review finding):
     child of that ticket (`parentId`), same project.
   - Found while working, but it belongs to a different area: the project that
     owns the affected code, with `relatedTo` the origin ticket. Not a child.
   - A small platform fix with a clear cause and a clear end: the "Platform
     fixes" project.
   - Still not clear: ask.
3. **Set the milestone** when the project has milestones.

## 3. Title

- Say the outcome in plain words. A person who does not know the code must
  understand it.
- No internal system names, file paths, property names or acronyms. Product terms
  stay (HubSpot, Tesla, Manheim, stage names).
- A ticket with no code change starts with `No code:`.

## 4. Description (for people)

In this order, and nothing else:

1. **One or two sentences**: what is wrong or missing, and why it matters. Include
   the one fact that shows it (a number, a date, an incident).
2. `**Job Story:** When <situation>, I want <capability>, so that <outcome>.`
3. `**Acceptance criteria:**` as checkboxes (`- [ ]`).
   - Each one is an outcome that a person who did not write the code can check.
   - No steps, no file names.
   - A decision is a valid criterion: "The ticket records the decision on X."
   - A parent's criteria must all close from its own sub tickets.
4. Only when a plan document exists: `Implementation plan in this ticket's plan
   document.`

A `No code:` ticket has a bold first line that names the deliverable.

Same plain language as the title. Short sentences. No acronyms.

## 5. Agent notes (for the session that starts the work)

A collapsed section at the end of the description:

```
>>> Agent notes

- ...

>>>
```

Keep only what saves the next session real work:

- Each fact found, with its source and date ("Axiom, dataset `vercel`, read on
  2026-12-14").
- Where to start: the files, routes, workflow types, table names, ids.
- What was not checked, and what is a guess.
- What needs the user's word (a production write, a HubSpot write, a delete).

Never write a secret, a token or a person's contact details. Do not write a plan
here. The session that starts the ticket plans against the code as it is then.

## 6. Plan document: only for what the code will not show

Create one only when the ticket carries a decision or context that a fresh
session cannot get from the code or the ticket:

- Code that was written and then cut: include it verbatim.
- A design decision that is already made, with the reason and the rejected
  option.
- Deferred work whose background lives in a pull request thread or a
  conversation.

Then: `save_document` with `issue: <identifier>`, title
`Plan: <ID> — <short slug>`. Attach it once. Do not also add it as a link.
No plan file goes into the repository.

## 7. Size and order

- Prefer small tickets that one pull request closes (250 changed lines, not
  counting tests and generated files).
- Set `blocks` and `blockedBy` so the order is visible in Linear.
- Set a priority only when you can give the reason in one line. Set no date and
  no limit value that is not measured.

## 8. Deferred work: close the loop

- Add `links` to the source pull request.
- Reply on the source review thread with the ticket id and title, then resolve
  it.
- Update any other place that recorded the deferral.

## 9. Report

Give the user each ticket as a link with its title next to the id, the placement,
and any priority you set with its reason.
