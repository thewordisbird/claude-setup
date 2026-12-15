# Done

- Work is done only after the verifier agent ran build, test and lint for every touched package. Show its report.
- After the verifier passes, run the reviewer agent on the diff and show its report. Fix every "must fix" finding, or tell me why not, before opening the pull request.
- The verifier and reviewer reports are for the last commit. Run both again after each later commit.
- The final report lists: each decision and its reason, the consultant's objections, the verifier and reviewer reports, and what waits for my word.
- Bug fixes: write the failing test first and show it failing for the right reason. Then fix the code without editing the test.
