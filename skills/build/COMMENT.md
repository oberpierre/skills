# Folding a review comment

`/build S1 <comment>` corrects a slice that was built and builds nothing new. Check the config, the plan and the working tree as `SKILL.md` says under "Before building", then do the following.

## Refuse

Refuse, naming the reason, building and committing nothing and starting no agent, when the slice is:

- `todo`: say to run `/build S<n>` first, naming the slice;
- `rework`: say to drop the comment, since a rework is carried out from its note;
- merged: its head, found below, is an ancestor of `origin/<default branch>`.

## Find the slice's commits

Slices are not always built in number order. When `git check-ignore -q <plan path>` says the plan is ignored, it has no history, so use the slice branches `slices/<feature>/S<n>`, `<feature>` being the plan's folder name: `<head>` is the tip of the slice's branch, and `<base>` is the tip of the other slice branch that is an ancestor of `<head>` with the fewest commits between them, or `git merge-base HEAD origin/<default branch>` when there is none. A `done` row with no branch stops the run, naming the branch. Otherwise use the plan's history. List `git log --format=%H -- <plan path>` newest first, and a commit turns row `S1` to `done` when `git show <commit> -- <plan path>` removes the row with another status and adds it with `done`, or adds it already `done`, as the commit that first adds the plan does for a one-commit slice. An edit to another cell of the row, such as a new `Issue` column, does not count.

- `<head>` is the first commit in that list that turns the slice's row to `done`.
- `<base>` is the first commit older than `<head>` that turns any other row to `done`, or `git merge-base HEAD origin/<default branch>` when there is none.

## Correct

Start the coding agent as `SKILL.md` describes under "Building", with the extra lines `Comment: <the comment>` and `Range: <base>..<head>` and the instruction to read `Comment:` in `SLICE.md`. It makes the corrections as the commit style says for a correction of a review finding. Note `<built>` with `git rev-parse HEAD` before it starts.

Then land the corrections as `FOLD.md` says. A fold rewrites the slice's commits and every commit built after them.

## Stop for review

Check that `git log --oneline --reverse <base>..HEAD` shows no `fixup!` or `squash!` subject, that a correction left on top ran the gate and that the slice's row is still `done`. Then report:

- the slice and the comment, in one sentence;
- the commits of `<base>..HEAD` that the comment changed, and the later slices' commits that were rewritten on top of them, each marked as such, oldest first;
- anything the agent could not verify.

Ask the user to review the commits, and stop.
