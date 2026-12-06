---
name: close
description: Close a feature's plan once every slice is done, by promoting the decisions you pick to ADRs, then open the pull request or merge the branch locally.
argument-hint: "[plan]"
disable-model-invocation: true
---

# Close: $ARGUMENTS

Running this is your approval of the last slice. It builds nothing and starts no coding agent, and it does each step itself with Bash.

The agent instructions file wins over this skill's defaults: when one of its rules conflicts with a step that writes, commits, pushes or files an issue, follow the rule, and ask the user only when following it would leave the step undone.

## Reading the argument

A plan is a path or the name of a folder under `docs/work/`. With no plan named, the plan is the only one under `docs/work/`, and with several or none, ask which and stop, naming each plan you found. Ask also when a word can be read only by guessing, such as a plan name that matches no folder, and close nothing until the user answers.

## Before closing

Do each step before any change, name each problem, and repair nothing yourself, since a repair would change what the user approved.

1. Read the plan's `**Branch:**` line and compare it with the branch you are on. Stop, naming the problem, when the plan has no `**Branch:**` line. When they differ, stop, naming the plan's branch as the one to switch to, since the branch lands from the branch the plan names.
2. Call the Skill tool with `is-config-sane`. Stop, naming each problem it reports with its line, when it reports any, and say to run `/setup`, which repairs the file. Then read `gate`, `commit_style` and `tracker`, which is `markdown` when the key is missing. `commit_style` is a preset, `arlo`, `arlo-features`, `conventional` or `plain`, which is the file of that name in the `styles` folder of the `build` skill, a sibling of this skill's folder, or it is a path to a style file in the repository.
3. Stop when `tracker` is `github` and `gh auth status` fails or `gh` is missing.
4. Stop when the plan has no slices table, or its table has a status other than `todo`, `done` or `rework`, a slice id used twice, or a `Blocked by` that names a slice not in the table, or `tracker` is `github` and the table has no `Issue` column, and then say to run `/slice`.
5. Run `git status --porcelain --untracked-files=no`, and stop, naming each file and saying to commit, stash or discard it, when a tracked file has uncommitted changes, the plan included unless `git check-ignore -q <plan path>` says it is ignored. Name the plan when it is the tracked file, and say to commit its edits, since the fold and `git rm` refuse a modified file.
6. Read the default branch from `origin/HEAD`, and ask the user which branch it is and stop when it is not set.

## Refuse

Stop, naming every slice that is `todo` or `rework` with its status, when any is, and delete no file, commit nothing, push nothing and open no pull request, since an open slice, or one reworked after review, needs its plan. When every open slice is a `todo` one whose Acceptance test starts with `manual:`, refuse nothing: follow `MANUAL.md`, then check again that no row is `todo` or `rework`.

## Fold

Follow `FOLD.md`, before any step below commits or lands.

## Close

1. Read the plan's decision log and judge each decision against three conditions: hard to reverse, would surprise a later reader, and the result of a real trade-off. Before proposing one, search `docs/adr/` and drop a decision that an existing ADR already records in substance. Suggest the ones that meet all three and remain, each with the reason, and put them to the user as one round, calling the Skill tool with `grilling`, then wait. When none remains, ask nothing.
2. Write each decision the user picks as an ADR in `docs/adr/`, numbered after the last one and written the way the others are. When `git check-ignore -q <the ADR's path>` says the path is ignored, leave the ADR uncommitted and never force-add it. Otherwise commit the ADRs in the configured commit style, as a documentation change: intention `d` in arlo, `docs:` in conventional, a plain description in plain.
3. When `git check-ignore -q <plan path>` says the plan is ignored, leave the plan where it is and commit nothing for it, since it never reaches the remote and holds the only copy of the log. Otherwise delete the plan with `git rm`, run the gate, and commit the deletion as the final commit, as a documentation change in the same way, with the summary `Close the <feature> plan`.

## What the body and the merge message say

Both open with a summary and go on with `## Decisions`. Keep a decision there only when a reviewer reading the diff would ask whether it is intended, such as a choice of behaviour, an interface or a trade-off the code shows, and leave out the decisions about how the work was run, such as the order of slices, who built them, rework rounds and the shape of commits. Write a kept decision as the log wrote it, except that a link to a file the branch does not track becomes plain text with the link dropped, since the reader cannot open it. A decision promoted to an ADR is left out, and a decision that waives a manual check is always kept.

## Landing the branch

Take a pull request, as `PULL_REQUEST.md` says, when `origin`'s URL host is `github.com`, in HTTPS or SSH form, and `gh auth status` succeeds. Otherwise merge locally, as `MERGE.md` says, because `origin` is elsewhere or `gh` is missing or not logged in. A logged-out `gh` reaches this only under `tracker: markdown`, since `tracker: github` stops at step 3 of "Before closing". Both close issues as `ISSUES.md` says.

With an ignored plan, delete each local branch `slices/<feature>/S<n>` with `git branch -D` only once the pull request is open or the local merge has succeeded, `<feature>` being the plan's folder name, since they only mark slices of a plan that is closed. When close stops on a refused or failed push, keep them and say so in the report.
