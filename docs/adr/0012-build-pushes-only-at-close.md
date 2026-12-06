# Build pushes at close and to an open pull request, forcing only a consented fold

`build` never pushes while slices are being built, reworked or corrected by a review comment before a pull request exists, and `/close` pushes the feature branch once, to open the pull request, never with `--force`. Besides that, `/revise`, with no pull request named, folds a correction into the commit it fixes only while that commit is not on `origin`, and lands it on top once the branch is there, so a later plain push is not rejected. It also pushes only the new commits of `/revise <PR>` to an open pull request's head branch, with a plain push and never forced, asking first where the repository's agent instructions file forbids pushing. At close, the one exception to never forcing is a branch the user already pushed as a backup, whose tree close finds identical to the local one: close asks whether it may force-push the folded branch with `--force-with-lease`, and pushes the branch unfolded and unforced on a no. When the branch lands by a local merge instead, nothing is pushed at all, the default branch included. Where the repository's agent instructions file forbids pushing, close first closes the slice issues and writes the pull request body to a file, then asks whether it may push, and on a no stops with the body written and the push and `gh pr create --body-file` commands printed, as ADR 0014 says, and where the branch is also on `origin` with an identical tree, a single question covers both that push and the force-push of the fold.

## Why

Before close, `build` rewrites the branch freely: fixups are squashed, reworks drop or rebuild commits, and a review comment's correction becomes a fixup. A branch that was already pushed would need a force-push after each of those, and a force-push to a shared remote is exactly the step a user should take by their own hand.

The cost is that the feature's work has no remote backup until close, so a lost machine loses the unpushed slices. A user who wants a backup pushes the branch themselves, and force-pushes it after the next rewrite.

## Note, 2026-12-03

This used to allow no force-push at all. Close now folds each commit that only sets a row to `done` into the commit before it, so a backup the user pushed earlier makes close's plain push fail, and the user's consent to one `--force-with-lease` push, given for a tree that is identical, changes history and never content.

## Note, 2026-12-03

Pushing at close used to be unconditional. It stays the default, and a repository's own rule against pushing now makes close ask first, because a skill's default must not override an instruction every agent in that repository obeys.

## Note, 2026-12-03

This used to allow `build` no push before close. A pull request's review comments arrive after close, with the branch already pushed, so `build`'s review command (now `/revise`), given a pull request, lands each correction on top and pushes it, which rewrites nothing and so needs no force.

## Note, 2026-12-04

This used to let `build`'s review command (now `/revise`) fold every correction with a target, whether or not the branch was already on `origin`, which made the next plain push fail. A target reachable from `origin/<branch>` now stays unfolded.

## Note, 2026-12-06

The command that corrects a branch from review findings or a pull request's review comments was an argument of `build`. It is the skill `/revise`, since one skill does one job, and the push rules above apply to it unchanged.

The command that closes a plan was an argument of `build`. It is the skill `/close`, since one skill does one job, and the push rules above apply to it unchanged.
