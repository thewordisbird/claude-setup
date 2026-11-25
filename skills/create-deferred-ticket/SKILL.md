---
name: create-deferred-ticket
description: Create a Linear ticket for work being deferred — from a PR review finding, cut scope, or a follow-up discovered mid-session. Use whenever the user says "make a deferred ticket", "ticket this for later", "defer this", "file a follow-up ticket", or whenever work is deliberately deferred during a PR/review (deferrals always get a ticket, same session). Enforces the description + job-story format with the implementation plan attached as a Linear document on the issue.
---

# Deferred-work ticket workflow

Every deliberate deferral gets a Linear ticket **in the same session** the
deferral happens — a deferral without a ticket is a silent drop. This skill
defines the required shape of that ticket.

## Ticket anatomy (strict)

A ticket has two parts with different jobs. Never mix them.

1. **Description** (`save_issue`) — human-readable, three pieces:
   - One or two sentences: what the ticket is for and why it exists.
   - A **Job Story**: `**Job Story:** When <situation>, I want <capability>,
     so <outcome>.`
   - The closing pointer line: `Implementation plan in this ticket's plan
     document.`
   NEVER put the implementation plan, file lists, or code in the description.

2. **Plan document** (`save_document` with `issue: <identifier>`) — titled
   `Plan: <ID> — <short slug>`. Self-contained: a fresh session must be able
   to pick up the ticket and implement without the originating conversation.
   Include:
   - **Background / why**: what was deferred, where from (PR number, review
     thread/comment IDs, session), and why it was deferred rather than done.
   - **Design decisions already made**, with reasoning — don't make the
     implementer re-litigate what was already settled.
   - **Files/paths** to create or modify (repo-relative, with line anchors
     where useful).
   - **Code that was written and then removed or cut** — embed it verbatim;
     deleted code's context must not be lost.
   - **Verification steps** (commands, expected results).
   - **Related** links: parent ticket, design docs, sibling tickets.

## Procedure

1. **Gather the deferral context** before creating anything: the source
   (PR + comment/thread IDs, or conversation decision), what exactly is
   deferred, and every design detail already worked out.
2. **Pick placement** — the new ticket inherits placement from the ticket
   that spawned the deferral, in this order:
   - **User said where it goes** ("sub-ticket of X", "add to project Y") —
     that wins, always.
   - **In-scope deferral** (hardening, cut scope, or review findings on the
     work being done): make it a **child of the ticket being worked**
     (`parentId`), and set `project` to that ticket's project if it has one.
     A standalone parent ticket with no project ⇒ just a sub-ticket.
   - **Out-of-scope discovery** (found while working, but belongs to a
     different area): do NOT parent it under the origin ticket — file it in
     the project/team that owns the affected code, link the origin ticket via
     `relatedTo`, and record where it was discovered in the plan doc.
   This skill applies in every session/repo and governs the ticket format.
   If placement is still ambiguous, ask.
3. **`save_issue`** with the description anatomy above. Also set:
   - `parentId` when the deferral belongs under a parent ticket.
   - `links: [{url, title}]` to the source PR so the ticket back-references it.
   - A sensible `priority` (deferred hardening is usually Medium unless the
     user says otherwise).
4. **`save_document`** parented to the new issue (`issue: <identifier>`,
   title `Plan: <ID> — <slug>`) with the full plan.
5. **Close the loop at the deferral site** — this is what makes the deferral
   traceable in both directions:
   - Reply on the source PR threads/comments with the ticket ID
     ("Now tracked as <ID>") and resolve them.
   - If the deferral was recorded anywhere else (docs, TODOs), update those
     references too.
6. **Report** the ticket URL(s) to the user in the final summary.

## Notes

- Multiple related deferrals from one review can share a ticket if they'd be
  implemented and reviewed together (e.g. "FKs + idempotency" as one schema
  hardening pass); otherwise one ticket per deferral.
- Plan docs are the persistent source of truth — if the deferral's design
  evolves later, update the plan doc, not just the code.
