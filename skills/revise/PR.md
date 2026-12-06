# Applying a pull request's review comments

`/revise <PR>` corrects the head branch of an open pull request from its unresolved review threads. Do steps 1 to 4 of "Before correcting" in `SKILL.md`, so the config is checked and `gate`, `commit_style` and `build_model` are read, except that step 4 does not stop on the default branch, since the pull request's own branch is checked below.

## Before correcting

Run `gh auth status`, and stop when `gh` is missing or logged out, since the threads come through `gh`. Read the pull request with `gh pr view <PR> --json headRefName,baseRefName,state`, and stop, correcting nothing, when `state` is not `OPEN`, naming it.

Switch to `headRefName` with `git switch` unless you are on it, and stop when that fails. Run `git fetch origin <headRefName>` and stop, saying to pull first, when `git rev-list HEAD..origin/<headRefName>` lists a commit, since a push would be rejected and a force-push is never the answer. Stop, saying so, when the pull request's head is the default branch.

## Read the threads

Run the command below, whose `--paginate` follows `reviewThreads` page by page and prints one JSON object per page, and keep each thread whose `isResolved` is false. A thread's `path` and `line` say where it points, `line` being null for an outdated one, and its first comment says what the reviewer wants.

```
gh api graphql --paginate -F owner='{owner}' -F repo='{repo}' -F number=<PR> -f query='query($owner:String!,$repo:String!,$number:Int!,$endCursor:String){repository(owner:$owner,name:$repo){pullRequest(number:$number){reviewThreads(first:100,after:$endCursor){pageInfo{hasNextPage endCursor} nodes{isResolved isOutdated path line comments(first:20){pageInfo{hasNextPage} nodes{author{login} body}}}}}}}'
```

When a kept thread's `comments` has `hasNextPage` true, stop and say so, since its later replies may already answer it.

Skip a kept thread that is already answered, since no thread is resolved here: one this conversation corrected on an earlier run, and one whose request the code at its `path` already meets, which you check by reading it. List each skipped thread in the report as already answered. Sort each remaining thread, whether a human or a review bot wrote it:

- **A thread that asks for a change** is an Important defect, corrected without asking.
- **A thread that asks a question, or whose change needs a choice the thread does not make,** is an Important question, kept for the report with nothing corrected for it. The user answers by running `/revise <PR>` again, and a question answered in this conversation is then a defect whose fix is that answer.
- **A thread that asks for nothing,** such as thanks or a remark, is listed in the report and never corrected.

When no thread is unresolved, correct nothing and say so.

## Correct

Every correction lands on top, because the branch is already pushed and a fold would rewrite it, so fold, blame and reorder nothing. Start the coding agent as `SKILL.md` describes under "Correct", giving each defect as the reviewer's request, where it is and `Target: none`. Under a style that makes corrections fixups, check that `git log --oneline --reverse <built>..HEAD` shows no `fixup!` or `squash!` subject.

## Push

When the corrections produced no commit, push nothing. Otherwise push them with `git push origin <headRefName>`, never with `--force`, `-f` or `--force-with-lease`. Stop and report a rejected push, since the answer is for the user to give.

When the agent instructions file forbids pushing, as "Commit, never push" does, ask first, as one round calling the Skill tool with `grilling`, whether you may push the branch, and push nothing before the answer. On a no, stop with the commits local and print `git push origin <headRefName>`.

## Report

Report:

- the corrections, each with the thread it answers and its commit, and whether the push happened;
- the threads that asked for nothing, left uncorrected, and those already answered;
- the questions, as one round, calling the Skill tool with `grilling`, with the user's answer given by running `/revise <PR>` again;
- anything the agent could not verify.

Reply to no thread and resolve none, since that is the reviewer's call. Ask the user to review the commits, and stop.
