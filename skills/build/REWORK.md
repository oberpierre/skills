# Carrying out a rework

A `rework` slice is carried out from its note, in place, and builds nothing new unless the note says to rebuild. Run the checks of `CHECKS.md` for the config, the plan and the working tree, then follow this file.

## Read the shape

The note names one of three shapes:

- **squash**: the commits of the slices it names are folded into the lowest-numbered of them, which survives with the behaviour of all;
- **revert**: the slice's behaviour is removed;
- **rebuild**: the slice keeps its row and its commits are replaced by new ones built from the note.

When the note names none of them, stop and name `/slice`, so that the note gets fixed. Refuse a slice whose commits are already in `origin/<default branch>`, as `COMMENT.md` says under "Refuse".

Call the row that survives the **subject**: the slice itself, or for a squash named by an absorbed row, such as the note "Squash into S1" on S2, the lowest-numbered row the note names. Carry a squash out on the subject and challenge it as the subject.

## Carry it out

Find the range of every slice the note involves as `COMMENT.md` says under "Find the slice's commits", and take `<base>` from the oldest and `<head>` from the newest. Note `<pre>` with `git rev-parse HEAD`, and with an ignored plan every slice branch too, from `git for-each-ref refs/heads/slices/`. With `tracker: github`, note the issue numbers of the rows the rework removes first, as `TRACKER.md` says, since the stop closes the issues.

Start the coding agent as `SKILL.md` says under "Building", with `Start: <base>` and the extra lines `Rework: <the note>` and `Range: <base>..<head>` and the instruction to read `Rework:` in `SLICE.md`. The commit style decides how the commits change:

- when the style makes corrections fixups, such as `arlo-features`, a revert drops the slice's commits by interactive rebase, and a squash and a rebuild rewrite them there;
- when the style makes each correction a commit of its own, such as `arlo`, history is never rewritten: a revert adds `git revert` commits, and a squash or a rebuild adds commits that do the same work.

The coding agent runs the gate on every rewritten commit and returns the table's final state, with the rework's line in `## Retro notes`, in the rework's last commit, or with an ignored plan in the working tree and the slice branches. When it reports a red commit, run `git rebase --abort` if a rebase is open, run `git reset --hard <pre>`, put each slice branch back with `git branch -f`, and stop, naming the commit that went red and the kind of failure.

## Challenge and stop

The rewrite removes `<start>` from history, so use `<base>` wherever "Challenging the slice" and `SLICE.md` say `<start>`.

Challenge the rework as `SKILL.md` says under "Challenging the slice", with `<plan path> <subject id> <base>..HEAD` and `<pre>` as `<built>`. Then check, for a squash or a rebuild, that the last commit of `git log --oneline <base>..HEAD` sets the subject's row to `done` with its Note empty, or with an ignored plan that the plan's row is `done` with its Note empty and the subject's slice branch is `HEAD`, that no absorbed row is left in the table, that no slice branch of an absorbed or removed row is left and that no subject line starts with `fixup!` or `squash!`. After a revert there is no `done` to check, and with an ignored plan no branch of the removed slice is left: the challenge still runs with the slice id on `<base>..HEAD`, and you check that the behaviour is gone and the row removed. Report as `SKILL.md` says under "Stopping for review", naming the shape and the rows that went, and ask the user to review the commits.

Inside `/build <plan>`, a rework has no stop of its own: its questions join the queue, and the run skips a row that a squash or a revert removed.
