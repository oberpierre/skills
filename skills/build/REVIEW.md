# Applying review findings

`/build review` corrects the branch you are on from the findings of the last `challenge` or `/code-review` in this conversation. It needs no plan, builds nothing new and touches no plan or tracker.

## Before correcting

From "Before building" in `SKILL.md`, check only the config and the tracked files of the working tree, and read the default branch from `origin/HEAD`. Skip the plan checks, and stay on the branch you are on.

Take the findings from the latest report of either kind in this conversation. When there is none, stop and say to run `challenge` or `/code-review` first. Sort each finding by the rules below, whichever report it came from:

- A `challenge` finding keeps its kind and its rating. A `/code-review` finding rated `important` is an Important defect, one rated `nit` is Minor, and one marked `pre_existing` is only listed and never corrected.
- **Critical and Important defects** are corrected without asking.
- **Critical and Important questions** are kept for the stop, and nothing is corrected for them yet. The user answers one by running `/build review` again, and a question answered in this conversation is then an Important defect whose fix is that answer.
- **Minor findings** are neither corrected nor asked. List them once in the report.

## Find each correction's commit

For each defect to correct, run `git blame --porcelain -L <first>,<last> HEAD -- <file>` over the lines the finding names. The target is the commit that last touched them, and the newest one when they span several. A target that is not in `git log <default branch>..HEAD` is not this branch's to rewrite, and a finding that names no file or line has no target. Both land on top.

## Correct

Note `<built>` with `git rev-parse HEAD`. Start the coding agent as `SKILL.md` describes under "Building", with these lines in place of the plan, slice and `E2E` lines:

```
Read <absolute path of SLICE.md in this skill's folder> and follow it.
Start: <built>
Review: <each defect to correct, numbered, with its title, where it is, what is wrong and its Target: <commit>, or none>
Gate: <gate command>
Commit style: <absolute path of the style file>
```

Add the instruction to read `Review:` in `SLICE.md`. Then land the corrections as `FOLD.md` says, with `<base>` the parent of the oldest target. When no correction has a target, they all stay on top, so skip the fold.

## Stop for review

Check that `git log --oneline --reverse <built>..HEAD` and the rewritten range show no `fixup!` or `squash!` subject. Then report:

- the corrections, each with the commit it corrected, and whether it was folded into it or landed on top;
- the `pre_existing` findings, left uncorrected;
- the questions, as one round, calling the Skill tool with `grilling`, with the user's answer given by running `/build review` again;
- the Minor findings, as a list headed `Minor findings` under that round, each with its title and where it is, left out when there are none;
- anything the agent could not verify.

Ask the user to review the commits, and stop.
