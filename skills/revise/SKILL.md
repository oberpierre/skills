---
name: revise
description: Correct the defects of the last challenge or code review and the Minor findings you pick, or a pull request's unresolved review comments, as corrections on the branch you are on.
argument-hint: "[M<n> ... | <PR>]"
disable-model-invocation: true
---

# Revise: $ARGUMENTS

Corrects the branch from review feedback. It needs no plan, builds nothing new and touches no plan or tracker. A coding agent makes each correction, and you hold its report.

## Reading the argument

Read the argument for what the user means. An argument that can only mean one of these is that form, however it is written.

- A pull request number such as `7` follows `PR.md` in this skill's folder, and the rest of this file applies only where it says so.
- Minor finding IDs such as `M1 M3`, or `M1-M3` for `M1` to `M3`, or words that can only mean the Minor findings listed, such as "the minor finding too", correct those findings as well as the defects of the latest report. When they answer an earlier stop or report, whose defects were already corrected, correct only those findings and not the defects again. A sentence after them that answers the last round in the conversation gives that round's answers.
- Nothing corrects the defects only.

Ask only when two readings would do different things, such as an ID that no finding has, and correct nothing until the user answers.

## Before correcting

1. Call the Skill tool with `is-config-sane`. Stop, naming each problem it reports with its line, when it reports any, and say to run `/setup`, which repairs the file. Repair nothing yourself.
2. Read `gate`, `commit_style` and `build_model`, which is `sonnet` when the key is missing. `commit_style` is a preset, `arlo`, `arlo-features`, `conventional` or `plain`, which is the file of that name in the `styles` folder of the `build` skill, a sibling of this skill's folder, or it is a path to a style file in the repository. Read the style file and any file it `extends:`.
3. Run `git status --porcelain --untracked-files=no`, and stop, naming each file and saying to commit, stash or discard it, when a tracked file has uncommitted changes.
4. Read the default branch from `origin/HEAD`, and ask the user which branch it is and stop when it is not set. Stop, correcting nothing, when you are on it, and say to switch to the feature branch, since the corrections would be committed onto the default branch.

## Take the findings

Take the findings from the latest report in this conversation of `challenge` or `/code-review`. Stop, saying to run one first, when there is none. Sort each finding, whichever report it came from:

- A `challenge` finding keeps its kind and rating. A `/code-review` finding rated `important` is an Important defect, one rated `nit` is Minor, and one marked `pre_existing` is listed in the report and never corrected.
- **Critical and Important defects** are corrected without asking.
- **Critical and Important questions** are kept for the report, with nothing corrected for them. The user answers one by running `/revise` again, and a question answered in this conversation is then an Important defect whose fix is that answer.
- **Minor findings** are not corrected unless the argument picks them, and then they are corrected as Important defects. The rest are listed once in the report, with duplicates merged, as a list headed `Minor findings` where each has an ID in order, `M1`, `M2` and so on, its title and where it is. When the argument answers an earlier report, keep that report's IDs. The IDs a user picks resolve against the most recent `Minor findings` list shown to them, whichever skill printed it, `/build`'s stop included, and not only against the latest report.

## Find each correction's commit

For each defect to correct, run `git blame --porcelain -L <first>,<last> HEAD -- <file>` over the lines the finding names. The target is the commit that last touched them, the newest one when they span several. A finding that names no file or line has no target. A target that is not in `git log <default branch>..HEAD` is not this branch's to rewrite and has none either. `<branch>` is the current branch. A target that `git merge-base --is-ancestor <target> origin/<branch>` finds on `origin` has none, since folding into it would make the next plain push fail. That check runs only when `git rev-parse --verify --quiet origin/<branch>` finds the branch on `origin`, since an unpushed branch has nothing there to protect and the check would fail with `fatal: Not a valid object name`. A target on an unpushed branch is kept. A defect with no target lands on top.

## Correct

Note `<built>` with `git rev-parse HEAD`. Start one coding agent with the Agent tool, as a general-purpose agent on the `build_model` model, in the foreground (`run_in_background: false`), so its report comes back as the tool's result. Hand it pointers only:

```
Read <absolute path of CODER.md in this skill's folder> and follow it.
Start: <built>
Review: <each defect to correct, numbered, with its title, where it is, what is wrong and its Target: <commit>, or none>
Gate: <gate command>
Commit style: <absolute path of the style file>
```

When the agent reports a stop instead of its commits, relay the stop to the user, naming the corrections it already committed, fold nothing and stop, since its red changes are left in the working tree. Say that once the user has resolved or discarded those changes, the next `/revise` folds or rewords the leftover corrections as `FOLD.md` says before it takes new findings, so no `fixup!` subject stays on the branch. Otherwise fold the corrections as `FOLD.md` says, with `<base>` the parent of the oldest target, and skip the fold when no defect has a target.

## Report

Check that `git log --oneline --reverse <built>..HEAD` shows no `fixup!` or `squash!` subject. Then report:

- the corrections, each with the commit it corrected, and whether it was folded into it or landed on top;
- the `pre_existing` findings, left uncorrected;
- the questions, as one round, calling the Skill tool with `grilling` with the findings, the user's answer given by running `/revise` again;
- the Minor findings left, as the list headed `Minor findings` above, for the user to pick from with `/revise M1 M3`, left out when there are none;
- anything the agent could not verify.

Ask the user to review the commits, and stop.
