# Applying review findings

`/build review [M<n> ...]` corrects the branch you are on from the findings of the last `challenge` or `/code-review` in this conversation. It needs no plan, builds nothing new and touches no plan or tracker.

## Before correcting

From `CHECKS.md`, check only the config and the tracked files of the working tree, and read the default branch from `origin/HEAD`. Skip the plan checks and the `gh` check, since review uses no tracker, and stay on the branch you are on. When you are on the default branch, stop, correct nothing and say to switch to the feature branch, since the corrections would otherwise be committed onto it.

Take the findings from the latest report of either kind in this conversation. When there is none, stop and say to run `challenge` or `/code-review` first. Sort each finding by the rules below, whichever report it came from:

- A `challenge` finding keeps its kind and its rating. A `/code-review` finding rated `important` is an Important defect, one rated `nit` is Minor, and one marked `pre_existing` is only listed and never corrected.
- **Critical and Important defects** are corrected without asking.
- **Critical and Important questions** are kept for the stop, and nothing is corrected for them yet. The user answers one by running `/build review` again, and a question answered in this conversation is then an Important defect whose fix is that answer.
- **Minor findings** are neither corrected nor asked, and are listed once in the report with duplicates merged and an ID each in order, `M1`, `M2` and so on. When the argument names IDs, such as `M1 M3`, correct exactly those as Important defects, using the IDs of the report the user is answering, and leave every other Minor finding listed. An ID that no finding has stops the run, naming it.

## Find each correction's commit

For each defect to correct, run `git blame --porcelain -L <first>,<last> HEAD -- <file>` over the lines the finding names. The target is the commit that last touched them, and the newest one when they span several. A target that is already on the default branch, so not in `git log <default branch>..HEAD`, is not this branch's to rewrite, since review never rewrites the default branch's history, and a finding that names no file or line has no target. Both land on top, and so does a target that `git rev-parse --verify --quiet origin/<branch>` finds the branch on `origin` for and that `git merge-base --is-ancestor <target> origin/<branch>` finds on it, since a fold would make a plain push fail.

## Correct

Note `<built>` with `git rev-parse HEAD`. Start the coding agent as `SKILL.md` describes under "Building", with these lines in place of the plan, slice and `E2E` lines:

```
Read <absolute path of SLICE.md in this skill's folder> and follow it.
Start: <built>
Review: <each defect to correct, numbered, with its title, where it is, what is wrong and its Target: <commit>, or none>
Gate: <gate command>
Commit style: <absolute path of the style file>
```

Add the instruction to read `Review:` in `SLICE.md`. Then land the corrections as `FOLD.md` says, with `<base>` the parent of the oldest target to fold into. When no correction has a target to fold into, they all stay on top, so skip the fold.

## Stop for review

Check that `git log --oneline --reverse <built>..HEAD` and the rewritten range show no `fixup!` or `squash!` subject. Then report:

- the corrections, each with the commit it corrected, and whether it was folded into it or landed on top;
- the `pre_existing` findings, left uncorrected;
- the questions, as one round, calling the Skill tool with `grilling`, with the user's answer given by running `/build review` again;
- the Minor findings left, as a list headed `Minor findings` under that round, each with its ID, its title and where it is, for the user to pick from with `/build review M1 M3`, left out when there are none;
- anything the agent could not verify.

Ask the user to review the commits, and stop.
