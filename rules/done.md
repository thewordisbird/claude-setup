# Done

- Work is done only after the verifier agent ran build, test and lint for every touched package. Show its report.
- After the verifier passes, run the reviewer agent on the diff and show its report. Fix every "must fix" finding, or tell me why not, before opening the pull request.
- Bug fixes: write the failing test first and show it failing for the right reason. Then fix the code without editing the test.
