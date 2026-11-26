# Docs

- A readme describes the system as it is now. Present tense. No history, no status, no ticket ids, no dates.
- It is for someone about to change the code. Keep what they must know to work safely: the rules that are easy to break, how the pieces fit, how to run it.
- A ticket changes a readme only when it changes one of those things. Most tickets do not touch it.
- Edit the section that already covers the topic. Add a new section only for a new topic. Delete what the change made untrue.
- What a ticket built goes in the commit message. How the code behaves goes in tests.
- Deferred work and known limits get a ticket, not a section.
- If a readme edit adds more than 20 lines, stop and say why before continuing.
