# A manual slice

A slice whose Acceptance test cell starts with `manual:` is pinned by a check no test can run, such as a live run, and the criterion follows the colon. Start no coding agent and write no test.

Put one round, calling the Skill tool with `grilling`, with one question for every manual `todo` slice, whatever it is blocked by, since nothing later would reach it. Each quotes the slice's criterion and recommends the answer the plan's history suggests. Then stop, since the user alone can say. The next message is the answer.

## A confirmed check

Set the slice's row to `done` in a commit that changes only that, in the configured commit style, after the gate passes. Close its issue as `ISSUES.md` says.

## A skipped check

Set the row to `done` with the Note `waived`, and add a decision to the plan's decision log saying the manual check of `S<n>`, quoting its criterion, was waived by the user. Commit both as above, then close its issue as `ISSUES.md` says. Say in the report that the check was waived. The decision goes into the body's `## Decisions`.

## An ignored plan

When `git check-ignore -q <plan path>` says the plan is ignored, make the same edits in the working tree and commit nothing. Mark the row's place with `git branch -f slices/<feature>/S<n> HEAD`, `<feature>` being the plan's folder name.

## What follows the answers

Once every answer in the round is recorded, check that no row is `todo` or `rework`, and carry on with the close from "Fold" through landing the branch, without stopping after the report.
