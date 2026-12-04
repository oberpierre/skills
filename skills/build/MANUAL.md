# A manual slice

A slice whose Acceptance test cell starts with `manual:` is pinned by a check no test can run, such as a live run, and the criterion follows the colon. Build nothing for it: start no coding agent and write no test.

Ask about it when its turn comes. Put one round, calling the Skill tool with `grilling`, with one question for every manual `todo` slice that is due, quoting its criterion and recommending the answer the plan's history suggests, and add any queued questions. A slice is due when every slice it is blocked by is `done`, except under `/build close`, which asks about every manual `todo` slice whatever it is blocked by, since nothing later would reach it. Then stop, since the user alone can say. The next message is the answer.

## A confirmed check

Set the slice's row to `done` in a commit that changes only that, in the configured commit style, after the gate passes. Close its issue as completed, as `TRACKER.md` says.

## A skipped check

Set the row to `done` with the Note `waived`, and add a decision to the plan's decision log saying the manual check of `S<n>`, quoting its criterion, was waived by the user. Commit both as above, then close its issue as not planned, as `TRACKER.md` says. Say in your report that the check was waived. `CLOSE.md` carries the decision into the pull request's `## Decisions`.

## An ignored plan

When `git check-ignore -q <plan path>` says the plan is ignored, make the same edits in the working tree and commit nothing. Mark the row's place with `git branch -f slices/<feature>/S<n> HEAD`, `<feature>` being the plan's folder name.

## What follows the answers

Once every answer in the round is recorded, the caller that asked carries on:

- `/build <plan>` carries on with the remaining slices.
- `/build close` carries on with the close, from its "Fold" step through landing the branch, and does not stop after reporting.
- `/build S<n>` stops after reporting.
