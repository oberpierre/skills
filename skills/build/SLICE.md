# Building one slice

You build one slice of a feature's plan. The message that pointed you here gives the plan, the slice id, the commit the slice starts from, the gate command and the commit style file, and optionally an `E2E` command. You work on the branch you are on: switch, create or push no branch. When the message gives `Review:`, go straight to "Review:" below and skip every other section, since they assume a plan and a slice.

## Read first

- The plan: the slice's row in its slices table, and its decision log. The decisions are made, so build what they say.
- The agent instructions file, which the harness has already loaded.
- The commit style file, and the file it `extends:`, if any.
- The code the slice touches, through the seam its acceptance test names.

## Test first, one behaviour per commit

The slice's acceptance test is named in its row, with the seam it observes the behaviour through. For each behaviour, in order:

1. Call the Skill tool with `tdd`, with an argument that names the behaviour, the seam the row names and the gate command, such as `<behaviour>, through <seam>, gate: <gate>`. For the slice's main behaviour, the argument also gives the acceptance test's name from the row. `tdd` writes the failing test, the least code and runs the gate, and it commits nothing.
2. When `tdd` reports green, run the gate on its own and read its exit status, and commit only when it passes, in a separate command and with a message in the commit style. A commit in the same command as the gate, or after a pipe that hides the gate's status, commits red code.
3. When `tdd` stops instead, the behaviour is red: go to "A red gate" and relay its stop.

A commit changes one behaviour and carries the test that pins it. Most slices are one or two commits. Never commit with `--no-verify`, and never weaken, skip or delete a test to make the gate pass.

When the plan file is not yet committed, add it to the slice's first commit. A plan the repository ignores, which `git check-ignore -q <plan path>` reports, is never added or committed, so wherever this file says a commit includes the plan's edit, an ignored plan's edit stays in the working tree.

## End-to-end check

When the message gives an `E2E` command, run it once, after the slice's last behaviour passes the gate and before you commit it. Never run it earlier or again for a green result. When it fails, fix the cause within the slice, as a change to the code or a test that belongs to the slice, run the gate, and run `E2E` once more. Commit when both pass.

## A red gate

`tdd` fixes a gate that fails after a change to the code and stops at the third failure, per behaviour. The same rule covers every gate or `E2E` run this file makes itself: fix the cause, run it again, and stop at the third failure after a change. Stop at once, without spending attempts, when you see before or during your first attempt that the plan or a decision contradicts the code or the data.

When you stop, whether `tdd` stopped or a run of your own failed, commit nothing for the behaviour that is red and leave its changes in the working tree. Behaviours that went green earlier stay committed. Never weaken, skip or delete a test, or change the gate, to turn it green.

Call `diagnosing-bugs` only under `Debug:`, never on a red run, since a fix made inside it escapes `tdd`'s attempt counter.

Reply with the stop, relayed from `tdd` or your own: the failing command, the output that matters, what was tried, the commits already in `<start>..HEAD`, and the kind of failure you believe it is:

- **a defect in your own code**;
- **a wrong premise**, where the plan or a decision contradicts what the code or the data does: quote both sides, and put the question the user must answer;
- **a broken environment**, such as a missing dependency, a service that is down or an expired credential: say what is missing.

## A question no decision answers

When the behaviour needs a choice the plan and its decision log do not make, such as where a piece of data lives or which of two designs to follow, do not choose it yourself. When no decision in the plan answers it, commit nothing for the behaviour that needs the choice, leave any changes in the working tree, and reply with:

- `Question:` and the question, with the options you see and the one you would recommend, relayed from `tdd` when it stopped on one;
- the commits already in `<start>..HEAD`.

## Answer:

When the message gives `Answer:`, the user has answered that question, and the plan's decision log now holds the answer. Read the decision log again, keep your changes in the working tree, and call `tdd` again with the same argument (behaviour, seam, gate) plus the answer. The plan edit is uncommitted, and your next commit includes it.

## Premise answer:

When the message gives `Premise answer:`, the user has answered the question you stopped on, and the plan's decision log now holds the answer. Read the decision log again, keep your changes in the working tree, and call `tdd` again with the same argument (behaviour, seam, gate) plus the answer, which starts a fresh count of three attempts in `tdd`. The plan edit is uncommitted, and your next commit includes it.

## Debug:

When the message gives `Debug:`, the user accepted the offer to debug a defect, and the message gives the failing command and its output. Keep your changes in the working tree and:

1. Call the Skill tool with `diagnosing-bugs`, and stop it at a confirmed diagnosis and a reproduction, which are its Phases 1 to 4. Make no fix inside it. Every stop or request for the user inside `diagnosing-bugs` comes back as a debug question: something only the user knows about the defect, access, an artifact or a permission when it cannot build a loop, and a redaction it asks about. For the ranked hypothesis list of its Phase 3, do not stop: proceed on your own ranking, as that skill allows when the user is away. On a debug question, commit nothing, leave your changes in the working tree, and reply with `Debug question:` and the question, with the options you see and the one you would recommend.
2. Remove what the diagnosis left in the working tree, as Phase 6 of `diagnosing-bugs` says: every `[DEBUG-...]` line of instrumentation, and every throwaway harness or script, keeping only the reproduction that becomes `tdd`'s test.
3. Call the Skill tool with `tdd`, with the same argument as the behaviour that was red (behaviour, seam, gate) plus the diagnosis, which starts a fresh count of three attempts.
4. Finish the section of this file you stopped in, under that section's own rules. From a first build, that is the remaining behaviours, the commit that sets the row to `done`, and the reply under "Done". From `Findings:` or `Comment:`, it is what that section says, so you add no second `done` commit and touch no plan that section leaves alone.

A gate that is still red after step 3 goes to "A red gate", and its stop is relayed as it says.

## Debug answer:

When the message gives `Debug answer:`, the user has answered your `Debug question:`. Keep your changes in the working tree, continue `diagnosing-bugs` from the phase you stopped in, with the answer, keeping the loop, the hypotheses and the answers you already have, and stopping at the same point as under `Debug:`. Call the Skill tool with `diagnosing-bugs` again only when its text is no longer in your context. Then carry on with steps 2 to 4 of `Debug:`.

## Done

End the slice with a commit that only sets the slice's Status in the plan's table to `done`, changing nothing else in the plan and no other file, in the commit style and behind the gate.

With an ignored plan, set the Status to `done` in the working tree instead and commit nothing for it. Mark the slice's last commit with the local branch `slices/<feature>/S<n>`, `<feature>` being the plan's folder name, made with `git branch -f slices/<feature>/S<n> HEAD`. That branch is the slice's mark in place of the commit.

Then reply with:

- the commits, as `git log --oneline --reverse <start>..HEAD` prints them;
- the acceptance test and the assertion that pins the behaviour;
- anything you could not verify.

## Findings

When the message gives `Findings:`, they are defects a challenge found in your slice. For each, in order:

1. When it is a behaviour, call the Skill tool with `tdd`, with an argument that names the finding, the seam of the test that already pins the corrected behaviour, or the seam the finding names when no test reaches it, and the gate command, such as `<finding>, through <seam>, gate: <gate>`. `tdd` writes the test that shows it, sees it fail and makes the least change, and it commits nothing. When `tdd` stops, go to "A red gate" and relay its stop. When it is not a behaviour, such as a name, a line of a doc or a comment, fix it directly.
2. Run the gate and commit as the commit style says for a correction, which under a style that makes corrections fixups is `git commit --fixup=<the commit that introduced it>`. Leave the squash to the one who started you.
3. Run the gate again.

Leave the commit that sets the row to `done` where it is, and touch no plan. A correction that stays a commit of its own lands after it, and the one who started you moves it, as `FOLD.md` says. With an ignored plan, leave the slice branch where it is for the same reason. Reply as above.

## Review:

When the message gives `Review:`, there is no plan and no slice, and the message gives the `Start:` commit and lists defects found in the branch, each with a `Target:` that is a commit or `none`. For each, in order:

1. When it is a behaviour, call the Skill tool with `tdd`, with an argument that names the finding, the seam of the test that already pins the corrected behaviour, or the seam the finding names when no test reaches it, and the gate command, such as `<finding>, through <seam>, gate: <gate>`. `tdd` writes the test that shows it, sees it fail and makes the least change, and it commits nothing. When `tdd` stops, reply with its stop as "A red gate" says, with `Start:` standing in for `<start>`, and commit nothing for that finding. When it is not a behaviour, such as a name, a line of a doc or a comment, fix it directly.
2. Run the gate on its own and commit as the commit style says for a correction of a review finding: with `git commit --fixup=<its Target>` where the style makes corrections fixups and the Target is a commit, and as a commit of its own otherwise, never a fixup. Never rewrite or squash history yourself, and touch no plan.

Reply with the commits you made as `git log --oneline --reverse <Start>..HEAD` prints them, the commit each fixes, and anything you could not verify.

## Comment:

When the message gives `Comment:` and `Range:`, the slice is built and a reviewer's comment corrects it. Read the commits of `Range:` oldest first, and decide which of them the comment concerns, since it may concern more than one.

For each, in history order:

1. When it is a behaviour, call the Skill tool with `tdd`, with an argument that names the correction, the seam of the test that already pins the corrected behaviour, or the seam the comment names when no test reaches it, and the gate command, such as `<correction>, through <seam>, gate: <gate>`. `tdd` writes the test that shows it, sees it fail and makes the least change, and it commits nothing. When `tdd` stops, go to "A red gate" and relay its stop. When it is not a behaviour, such as a name, a line of a doc or a comment, fix it directly.
2. Run the gate on its own and commit as the commit style says for a correction of a review finding: with `git commit --fixup=<that commit>` where the style makes corrections fixups, and as a commit of its own where it does not. Never rewrite or squash history yourself, and leave the plan's table alone, since the slice stays `done`.

Reply with the commits you made as `git log --oneline --reverse <start>..HEAD` prints them, the commit each fixes, and anything you could not verify.

## On top:

When the message gives `On top:` and `Range:`, the commits of `Range:` are your corrections, made as fixups that could not be folded. Reword each as a commit of its own in the commit style, with `git rebase -i <the commit before Range>` and `GIT_SEQUENCE_EDITOR` set to a script that follows each pick of the todo with `exec git commit --amend -m '<its message>'` and `exec <gate>`, so the gate runs on each reworded commit. Choose each message for the correction it makes, leave no `fixup!` subject, touch no commit outside `Range:`, run no `git reset`, and leave the plan's table alone. Pass `--update-refs` to that rebase.

## Rework:

When the message gives `Rework:` and `Range:`, the slices in `Range:` are built and the note says how to change them. Carry it out in place with `GIT_SEQUENCE_EDITOR` and `git rebase -i --update-refs --exec '<gate>' <base>` when the commit style makes corrections fixups, so the gate runs on every rewritten commit, and as new commits behind the gate otherwise. Whatever a rework builds anew, under every commit style, goes through `tdd` with the row's seam and the gate, as "Test first" says. A rebase that stops on a conflict or a red commit is a red gate: stop as "A red gate" says.

- **Squash**: fold the commits of the absorbed slices into the last commit of the lowest-numbered slice, so its behaviour covers all of them, and give that commit one message in the commit style for the merged behaviour. Keep every test.
- **Revert**: under a fixup style, drop the slice's commits with the tests that pinned the behaviour. Under a style that never rewrites history, add `git revert` commits for them.
- **Rebuild**: under a fixup style, drop the slice's commits in an interactive rebase with a `break` at the slice's position. When it stops there, build the slice from the note as above, then run `git rebase --continue`, which replays the later commits behind `--exec '<gate>'`.

Then change the plan's table in the rework's last commit, folding in any commit that only marked the rows `rework`, and append the line `- Rework S<n> (<shape>): <note>` under the `## Retro notes` heading at the end of the plan, creating the heading when the plan has none, with `S<n>` the reworked row, which is the row that carries the note and, for a squash, the surviving row, `<shape>` as `squash`, `revert` or `rebuild`, and `<note>` that row's Note as written, because the commit clears the Note or removes the row and the line is what keeps it. Change nothing else in the plan. A squash merges the absorbed behaviour into the surviving row's Behaviour and removes the absorbed rows. A revert removes the row. A rebuild keeps it. A surviving row is `done` with its Note cleared. Reply as under "Done".

With an ignored plan, make those changes in the working tree and commit nothing for it, and change the slice branches instead, so that each remaining `done` slice's branch is its last commit: a revert deletes the removed slice's branch, a squash deletes the absorbed slices' branches and moves the surviving slice's to the squashed commit, and a rebuild moves the slice's to its new last commit, each with `git branch -f` or `git branch -D`.
