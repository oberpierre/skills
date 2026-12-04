# Applying a pull request's review comments

`/build review <PR>` corrects the head branch of an open pull request from its unresolved review threads. It needs no plan, builds nothing new and touches no plan or tracker.

## Before correcting

From `CHECKS.md`, check only the config and the tracked files of the working tree, skipping the plan checks. Run `gh auth status` whatever the tracker is, since the threads come through `gh`, and stop when `gh` is missing or logged out. Read the pull request with `gh pr view <PR> --json headRefName,baseRefName,state`, and stop, correcting nothing, when `state` is not `OPEN`, naming it.

Switch to `headRefName` with `git switch` unless you are on it, and stop when that fails. Run `git fetch origin <headRefName>` and stop, saying to pull first, when `git rev-list HEAD..origin/<headRefName>` lists a commit, since a push would be rejected and a force-push is never the answer. Read the default branch from `origin/HEAD`, and stop, saying so, when the pull request's head is that branch.

## Read the threads

Run the command below, whose `--paginate` follows `reviewThreads` page by page and prints one JSON object per page, and keep each thread whose `isResolved` is false. A thread's `path` and `line` say where it points, `line` being null for an outdated one, and its first comment says what the reviewer wants.

```
gh api graphql --paginate -F owner='{owner}' -F repo='{repo}' -F number=<PR> -f query='query($owner:String!,$repo:String!,$number:Int!,$endCursor:String){repository(owner:$owner,name:$repo){pullRequest(number:$number){reviewThreads(first:100,after:$endCursor){pageInfo{hasNextPage endCursor} nodes{isResolved isOutdated path line comments(first:20){pageInfo{hasNextPage} nodes{author{login} body}}}}}}}'
```

When a kept thread's `comments` has `hasNextPage` true, stop and say so, since its later replies may already answer it.

Skip a kept thread that is already answered, since no thread is resolved here: one this conversation corrected on an earlier run, and one whose request the code at its `path` already meets, which you check by reading it. List each skipped thread in the report as already answered. Sort each remaining thread, whether a human or a review bot wrote it:

- **A thread that asks for a change** is an Important defect, corrected without asking.
- **A thread that asks a question, or whose change needs a choice the thread does not make,** is an Important question, kept for the stop with nothing corrected for it. The user answers by running `/build review <PR>` again, and a question answered in this conversation is then a defect whose fix is that answer.
- **A thread that asks for nothing,** such as thanks or a remark, is listed in the report and never corrected.

When no thread is unresolved, correct nothing and say so.

## Correct

Every correction lands on top, because the branch is already pushed and a fold would rewrite it. Nothing is folded, blamed or reordered. Note `<built>` with `git rev-parse HEAD`. Start the coding agent as `SKILL.md` describes under "Building", with these lines in place of the plan, slice and `E2E` lines:

```
Read <absolute path of SLICE.md in this skill's folder> and follow it.
Start: <built>
Review: <each defect to correct, numbered, with the reviewer's request, where it is, and Target: none>
Gate: <gate command>
Commit style: <absolute path of the style file>
```

Add the instruction to read `Review:` in `SLICE.md`. Under a style that makes corrections fixups, the agent's commit for a `Target: none` defect is a commit of its own, so check that `git log --oneline --reverse <built>..HEAD` shows no `fixup!` or `squash!` subject.

## Push

When the corrections produced no commit, push nothing. Otherwise push them with `git push origin <headRefName>`, never with `--force`, `-f` or `--force-with-lease`. When the push is rejected, stop and report it, since the answer is for the user to give.

When the agent instructions file forbids pushing, as "Commit, never push" does, ask first, as one round calling the Skill tool with `grilling`, whether you may push the branch, and push nothing before the answer. On a no, stop with the commits local and print `git push origin <headRefName>`.

## Stop for review

Report:

- the corrections, each with the thread it answers and its commit, and whether the push happened;
- the threads that asked for nothing, left uncorrected, and those already answered;
- the questions, as one round, calling the Skill tool with `grilling`, with the user's answer given by running `/build review <PR>` again;
- anything the agent could not verify.

Reply to no thread and resolve none, since that is the reviewer's call. Ask the user to review the commits, and stop.
