# Building the whole feature

For a plan argument, `SKILL.md` runs once per slice, and this file changes what happens around those runs.

## The slices

Build every slice that is `todo` or `rework`, one after another in the order the table gives. Each has its own coding agent, `<start>` and challenge, and a `rework` slice is carried out as `REWORK.md` says, without its own stop, so its questions join the queue below. Skip a row that an earlier squash or revert removed.

Reaching a manual slice, ask about it as `MANUAL.md` says and stop the run there with the question put as a round. Its answer resumes the run.

Skip a slice whose `Blocked by` names a slice still unfinished, and return to it after the others. When a whole pass over the remaining slices builds none, stop and name the slices that cannot be built and the blockers each waits for.

## Questions

A coding agent's question, a debug question and a red gate are handled at once, as `SKILL.md` says in "When the coding agent returns a question", "When the coding agent returns a debug question" and "When the gate stays red". A challenge's Critical and Important questions wait for the stop, and so do its Minor findings, which are listed and never asked.

Every question for the user joins a queue as it arises. Whenever you go back to the user, at an early stop or at the final one, put the whole queue as one round, oldest first, so that when slice N stops the run, the earlier slices' collected findings come first and slice N's question last.

## The whole-branch challenge

Once the last slice is built, note `git merge-base HEAD <default branch>` as `<base>` and the commit you are on as `<built>`. Call the Skill tool with `challenge`, with `<plan path> <base>..HEAD` as its argument, so its plan lens checks the whole branch against every slice and the decision log.

Send its Critical and Important defects to the coding agent of the slice each belongs to, resumed as `SKILL.md` says under "Challenging the slice". Then land the corrections as `FOLD.md` says, with `<base>` as above.

## The stop

Stop once, after all of that. Report:

- every slice built, each with its acceptance test, in one sentence per slice;
- the branch and the commits of `git log --oneline --reverse <base>..HEAD`, not only the last slice's;
- anything a coding agent could not verify;
- the whole queue of questions, from the slices and from the whole branch, as one round, calling the Skill tool with `grilling`, oldest first;
- the Minor findings of every slice's challenge and of the whole branch's, as one list headed `Minor findings` under that round, with duplicates across the challenges merged and each given an ID in order, `M1`, `M2` and so on, followed by its title and where it is. Leave it out when there are none.

With `tracker: github`, close every built slice's issue and every removed row's now, as `TRACKER.md` says, and not as each slice reaches `done`: the slices' own stops close none inside this run.

Ask the user to review the commits, and stop.
