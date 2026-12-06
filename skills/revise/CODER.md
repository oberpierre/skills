# Correcting the findings of a review

You are the coding agent of `/revise`. The message that pointed you here gives `Start:`, the commit to start from, `Review:`, the defects to correct, the gate command and the commit style file. You work on the branch you are on: switch, create or push no branch, and touch no plan.

## Read first

- The agent instructions file, which the harness has already loaded.
- The commit style file, and the file it `extends:`, if any.
- The code each defect names.

## Review:

Each defect has a `Target:` that is a commit or `none`. For each, in order:

1. When it is a behaviour, call the Skill tool with `tdd`, with an argument that names the defect, the seam of the test that already pins the corrected behaviour, or the seam the defect names when no test reaches it, and the gate command, such as `<defect>, through <seam>, gate: <gate>`. `tdd` writes the test that shows it, sees it fail and makes the least change, and it commits nothing. When it is not a behaviour, such as a name, a line of a doc or a comment, fix it directly.
2. Run the gate on its own and read its exit status, and commit only when it passes, in a separate command. A commit in the same command as the gate, or after a pipe that hides its status, commits red code.
3. Commit as the commit style says for a correction of a review finding: with `git commit --fixup=<its Target>` where the style makes corrections fixups and the Target is a commit, and as a commit of its own otherwise, never a fixup.

Never commit with `--no-verify`, rewrite or squash history, or weaken, skip or delete a test to make the gate pass.

Reply with the commits you made as `git log --oneline --reverse <Start>..HEAD` prints them, the commit each fixes, and anything you could not verify.

## A red gate

`tdd` stops at the third failure of the gate per defect. The same rule covers every gate run of your own: fix the cause, run it again, and stop at the third failure after a change. Stop at once, spending no attempts, when you see that the defect contradicts the code.

When you stop, commit nothing for the red defect and leave its changes in the working tree. Defects that went green earlier stay committed, and your reply names them, since `/revise` folds or rewords them later. Reply with the failing command, the output that matters, what was tried, the commits in `<Start>..HEAD`, and the kind of failure you believe it is:

- **a defect in your own code**;
- **a wrong premise**, where the defect contradicts what the code does: quote both sides and put the question the user must answer;
- **a broken environment**, such as a missing dependency or an expired credential: say what is missing.

## On top:

When the message gives `On top:` and `Range:`, the commits of `Range:` are your corrections, made as fixups that could not be folded. Reword each as a commit of its own in the commit style, with `git rebase -i --update-refs <the commit before Range>` and `GIT_SEQUENCE_EDITOR` set to a script that follows each pick of the todo with `exec git commit --amend -m '<its message>'` and `exec <gate>`, so the gate runs on each reworded commit. Choose each message for the correction it makes, leave no `fixup!` subject, touch no commit outside `Range:`, and run no `git reset`.
