# Loop

## One loop
- Build, verify, review, fix and re-review are one loop. Run all of it. A review with findings is not a stop.
- Stop after two fix rounds. Report the findings that remain.
- When you have a recommendation, act on it. Tell me the decision and the reason, one line each.
- After the reviewer passes, open the pull request. Do not ask first.
- Stop only for an action under "My word", or when you cannot continue: a missing permission, a failed signing, a blocked secret.

## Plan
- Write the plan from `origin/main`, not from the working tree. Fetch first.
- Single-ticket work: write the plan, then give it to the consultant agent. Do not wait for me.
- Record each objection and your decision on it. A "blocking" objection changes the plan, or you tell me why not.
- Keep the same consultant for the session. Put each later decision to it before you act: a direction change, a cut, a split.
- Multi-ticket work: wait for my approval of the plan.

## My word
These need my word every time. My word for one action does not cover the next action.
- A merge.
- A production write.
- A flag turned on.
- A Terraform apply.
- A write to HubSpot, Customer.io or Slack.
- A new Linear ticket under a parent.

Hands-on procedures stay one step per message.
