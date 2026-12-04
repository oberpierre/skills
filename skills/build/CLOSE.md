# Closing a plan

`/build close [plan]` and `/build [plan] close` close the feature's plan. `ARGUMENTS.md` says how to recognise `close` and which plan is meant, so apply it before anything below. Running the command is the user's approval of the last slice.

Before anything else, compare the branch you are on with the plan's `**Branch:**` line. When they differ, close nothing, and stop, naming the plan's branch as the one to switch to. Delete no file, commit nothing, push nothing, merge nothing and open no pull request, since the plan is deleted unless the repository ignores it, and the branch landed from the branch it names.

Check the config, the plan and the working tree as `CHECKS.md` says, leaving out the check of a named slice, and read the default branch from `origin/HEAD`.

## Refuse

Close nothing, and stop, naming every slice that is `todo` or `rework`, with its status, when any slice is. Delete no file, commit nothing, push nothing and open no pull request, since a slice that is still open, or reworked after review, needs its plan. When every open slice is a `todo` one whose Acceptance test starts with `manual:`, refuse nothing: ask about all of them in one round whatever each is blocked by, as `MANUAL.md` says, then check again that no row is `todo` or `rework` and carry on once every answer is recorded.

## Fold

A commit that only sets a slice's row to `done` marked the slice's range while it was built and tells a reviewer nothing, so fold each into the commit before it, before any step below commits or lands. An ignored plan has no such commit, so skip this.

1. When the branch lands as a pull request, as the test below decides, and `git rev-parse --verify --quiet origin/<branch>` finds its remote-tracking branch, which the push that backed it up left and which `--force-with-lease` compares against, run `git diff --quiet origin/<branch> HEAD`. When it shows a change, fold nothing and ask nothing. Otherwise a fold would make the plain push fail, so put one round to the user, calling the Skill tool with `grilling`, asking whether you may force-push the folded branch with `--force-with-lease`, and wait. Fold, rebase and push nothing before the answer. On a no, fold nothing and push the branch as it is, the `done` commits included. Where the agent instructions file forbids pushing, as "Commit, never push" does, ask one question that also covers the push, since step 7 would otherwise ask it again: force-push the folded branch with `--force-with-lease`, push the branch unfolded, or push nothing. On the last, fold nothing, and step 7 prints its commands without asking again.
2. List `git log --reverse origin/<default branch>..HEAD`, and mark each commit whose diff is the plan file alone, setting a row's Status to `done`, except a commit that adds the plan file or comes first in the list, since neither has a commit before it to fold into. Run `GIT_SEQUENCE_EDITOR=<script> git rebase -i --exec '<gate>' $(git merge-base origin/<default branch> HEAD)`, the script changing the `pick` of each marked commit to `fixup`, so the gate runs on every rewritten commit and every other commit keeps its place and subject. A marked commit directly follows the one before it, so the fold cannot conflict. When the rebase stops anyway, run `git rebase --abort`, fold nothing and say so in the report. Never resolve a conflict or fix a commit mid-rebase.

## Close

Do each step yourself with Bash, in this order, and start no coding agent. Steps 1 to 3 are the same whichever way the branch lands.

1. Read the plan's decision log and judge each decision against three conditions: hard to reverse, would surprise a later reader, and the result of a real trade-off. Before proposing one, search `docs/adr/` and drop a decision that an existing ADR already records in substance. Suggest the ones that meet all three and remain, each with the reason, and put them to the user as one round, calling the Skill tool with `grilling`, then wait. When none meets them, there is nothing to ask, so go on.
2. Write each decision the user picks as an ADR in `docs/adr/`, numbered after the last one and written the way the others are. When `git check-ignore -q <the ADR's path>` says the path is ignored, leave the ADR uncommitted and never force-add it. Otherwise commit the ADRs in the configured commit style, as a documentation change: intention `d` in arlo, `docs:` in conventional, a plain description in plain.
3. When `git check-ignore -q <plan path>` says the plan is ignored, leave the plan where it is and commit nothing for it, since it never reaches the remote and holds the only copy of the log. Otherwise delete the plan with `git rm`, run the gate, and commit the deletion as the final commit, as a documentation change in the same way, with the summary `Close the <feature> plan`.

Then land the branch one of two ways. Take a pull request when `origin`'s URL host is `github.com`, in HTTPS or SSH form, and `gh auth status` succeeds. Otherwise, because `origin` is elsewhere, or `gh` is missing or not logged in, merge locally. A logged-out `gh` reaches this only under `tracker: markdown`, since `tracker: github` stops at the config check.

## What the body and the merge message say

Both open with a summary of one or two sentences saying what the feature does, taken from the plan's opening paragraph, and go on with `## Decisions`. Keep a decision there only when a reviewer reading the diff would ask whether it is intended, such as a choice of behaviour, an interface or a trade-off the code shows. Leave out the decisions about how the work was run, such as the order of slices, who built them, rework rounds and the shape of commits, since the diff shows none of them. Write a kept decision as the log wrote it, except that a link to a file the branch does not track becomes plain text with the link dropped, since the reader cannot open it. A decision promoted to an ADR is left out, and a decision that waives a manual check is always kept. The merge message of a local merge carries neither the retro notes nor the `Plan:` line, since a `--no-ff` merge keeps the plan's history.

### A pull request

5. When `tracker` is `github`, close each slice issue still open, before opening the pull request: for each row's `#<n>` in the plan's `Issue` column, `gh issue view <n> --json state`, and when it is open, `gh issue close <n> --reason completed`. The parent is not a slice issue and is left alone.
6. Write the pull request's body to `"$(git rev-parse --git-dir)/PR_BODY.md"`, which no commit can pick up and which is right in a linked worktree, where `.git` is a file: the summary, `## Decisions` followed by the decisions kept, `## Retro notes` followed by the `- ` lines of the plan's `## Retro notes` section as the plan holds them, a line `Plan: docs/work/<feature>/plan.md` naming the plan's own path, and then `Closes #<parent>` from the plan's `**Issue:**` line. Leave that line out when the plan has none, and ask nothing about it. Leave the `## Retro notes` heading out when the plan has no such lines, and write the `Plan:` line regardless.
7. Push the branch with `git push -u origin <branch>`, never the default branch. Force-push only when the user allowed it under "Fold", and then with `--force-with-lease` and nothing stronger. When the agent instructions file forbids pushing, as "Commit, never push" does, and "Fold" has not already asked, ask first, as one round calling the Skill tool with `grilling`, whether you may push the branch, and push nothing before the answer. On a no, or on the answer to push nothing, stop here: open no pull request, and print the two commands that finish the job, `git push -u origin <branch>`, with `--force-with-lease` after `push` when the fold rewrote a branch already on origin, and `gh pr create --base <default branch> --head <branch> --title '<title>' --body-file "$(git rev-parse --git-dir)/PR_BODY.md"`, with each `'` in the title written `'\''` so that an apostrophe does not end the quoting.
8. Open the pull request with `gh pr create --base <default branch> --head <branch> --title '<title>' --body-file "$(git rev-parse --git-dir)/PR_BODY.md"`, titled with the plan's title, quoted as step 7 says.

Leave the parent open, since it closes when the pull request merges. Report the pull request's URL, or on a refused push the body file and the two commands, each slice issue you closed by number, the decisions promoted, and that the plan stays readable in the branch's history, or with an ignored plan, that it stays in place. Review of the pull request's comments then happens outside `build`.

### A local merge

5. Switch to the default branch and run `git merge --no-ff <branch>` with a message whose first line is written in the configured commit style, as the plan-deleting commit is, with the intention that fits and a summary naming the feature, and whose body is the summary followed by `## Decisions` and the decisions kept. Never fast-forward, and push nothing: not the branch and not the default branch, since nobody has asked for the default branch to be published.
6. When `tracker` is `github`, which means `gh` is logged in, close the parent issue named by the plan's `**Issue:**` line with `gh issue close <parent> --reason completed`, once the merge has succeeded. Skip it when the plan has none, or when `tracker` is not `github`.
7. When `tracker` is `github`, close each slice issue still open after the merge, as step 5 of a pull request does: `gh issue view <n> --json state` for each `#<n>` in the plan's `Issue` column, then `gh issue close <n> --reason completed` when it is open.

Report the merge commit, each slice issue you closed by number, the decisions promoted, and that the plan stays readable in the branch's history, or with an ignored plan, that it stays in place.

## After landing

With an ignored plan, delete each local branch `slices/<feature>/S<n>` with `git branch -D` only once the pull request is open or the local merge has succeeded, `<feature>` being the plan's folder name, since they only mark slices of a plan that is closed and `/build S<n> <comment>` stops on a `done` row without one. When close stops on a refused or failed push, keep them and say so in the report.
