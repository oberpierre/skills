# The gate reruns on every rewritten commit

Whenever `build` rewrites history, squashing a slice's fixups, carrying out a rework or folding a review comment, it runs the gate on every commit the rewrite produces, with `git rebase -i --exec '<gate>'`, and not only on the new tip. The cost is accepted even for a slow gate, such as a Bazel build, where a one-line fixup early in a long branch reruns it once per later commit.

When a rework's rebase goes red or conflicts, `build` runs `git rebase --abort`, restores the branch to exactly the commit it was on before the rewrite, and stops, naming the commit that went red and the kind of failure. Nothing can land on top there, because a rework replaces commits.

When the rebase that folds a correction goes red or conflicts, `build` runs `git rebase --abort`, which leaves the corrections as commits on top of the branch, and lands them there in the commit style, each behind the gate. A fold saves effort and is never required, so a correction that cannot fold is not a reason to stop. It never resets.

A correction that lands on top of the slice's `done` commit, with nothing built after it, is then moved before that commit with one reorder, so the slice's last commit is still the one that only sets its row and its commits run from its start to that commit. With an ignored plan there is no such commit, and the slice's branch moves to the corrections instead. Every rebase passes `--update-refs`, so the slice branches follow the commits they mark.

`build` never resolves a conflict or fixes a red commit mid-rebase.

## Why

ADR 0002 makes the commit the unit of review, and a commit attests that the gate passed on it by itself. A rewrite changes every commit after the one it touches, so a green tip says nothing about the commits beneath it, and a reviewer reading them one at a time would be reading unattested states.

Fixing mid-rebase applies ADR 0005's three remedies inside an operation that can be left half done, so a mistake there leaves the repository partly rewritten. Aborting returns to a state that was already green. For a rework the user then decides what happens next. For a correction the choice is already made, since the same correction on top is a green commit the user can review.

## Notes

- Until the correction-on-top change, a fold that conflicted or went red restored the branch with `git reset --hard` and stopped. That left a correction the user had asked for undone, because a fold is only a preference about where the commit sits.
