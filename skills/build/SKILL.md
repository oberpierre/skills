---
name: build
description: Build one slice of a feature's plan, or every remaining slice, test-first and one commit per behaviour behind the gate, challenge the result, then stop for your review.
argument-hint: "[plan] [S<n> [comment] | close] | review [<PR> | M<n> ...]"
disable-model-invocation: true
---

# Build: $ARGUMENTS

Read `ARGUMENTS.md` in this skill's folder first and follow it: it says which plan, slice, comment or command the argument is. Build the slice it names, such as `S1`, from the feature's plan. When words follow the slice id, they are a review comment, and you build nothing: see "When the slice is a rework, or there is a review comment". When `review` is the command, read `REVIEW.md` in this skill's folder, or `PR.md` when a pull request number follows it, and follow it instead of building, since it needs no plan. When `close` is the command, read `CLOSE.md` in this skill's folder and follow it instead of building. When the argument is only a plan, read `FEATURE.md` in this skill's folder and follow it, which builds every remaining slice with the sections below. A slice whose Acceptance test cell starts with `manual:` is never built: read `MANUAL.md` in this skill's folder and follow it for that slice, wherever it comes up. With no other word, `LIST.md` lists the slices of the plan, or of every plan, and suggests the next one, and everything below is skipped.

You do not write the slice's code yourself. A coding agent builds it, and you hold its report and nothing else, so you stay small enough to run a whole feature.

The agent instructions file wins over this skill's defaults: when one of its rules conflicts with a step that writes, commits, pushes or files an issue, follow the rule, and ask the user only when following it would leave the step undone.

## Before building

Read `.agents/config.yml`:

- `gate` is the command that checks the whole repository. A commit is made only when it passes.
- `commit_style` names a preset, `arlo`, `arlo-features`, `conventional` or `plain`, which is the file of that name in the `styles` folder beside this skill, or a path to a style file in the repository.
- `build_model` is the model the coding agent runs on, `sonnet` when the key is missing.
- `e2e`, when present, is a command like `gate`.
- `tracker` is `markdown` or `github`, `markdown` when the key is missing.

Check the file before you build anything, and stop, naming each problem and the line to add or change, when:

- the file is not valid YAML, or `gate` or `commit_style` is missing;
- `gate` or `e2e` is empty or not a string;
- `commit_style` names neither a preset nor an existing file;
- the style file, or the preset, `extends:` a style that itself extends another;
- `tracker` has any other value;
- `tracker` is `github` and `gh auth status` fails or `gh` is missing.

When the stop is for any problem but the `gh` check under `tracker: github`, also say to run `/setup`, which repairs the file.

Never guess a value from the repository. An unknown `build_model` cannot be checked in advance: when the coding agent fails to start on it, stop with that error.

Read the plan's slices table and its `**Branch:**` line. Check the plan before you build anything, and stop, naming each problem and building nothing, when:

- the plan has no `**Branch:**` line or no slices table;
- the table breaks the rules `slice` sets for it, and a `manual:` Acceptance test cell is not a break: a missing column, a status other than `todo`, `done` or `rework`, an id used twice, or a `Blocked by` that names a slice that is not in the table;
- a `rework` row has an empty note;
- the slice named is not in the table;
- `tracker` is `github` and the table has no `Issue` column, and then also name `/slice` to mirror the slices.

Never repair the plan yourself, since that would change what the user approved. A slice named by id must be `todo` or `rework`, and a plan builds every slice that is either.

Check the tracked files of the working tree too, with `git status --porcelain --untracked-files=no`, and stop, building nothing, when one other than the plan has uncommitted changes. The plan is exempt because its uncommitted edits are your own decision-log answers, which the coding agent commits next. Untracked files are not checked, since `reset --hard` leaves them alone. Name each file and say to commit, stash or discard the changes, since `reset --hard` would erase them, a red-gate attempt a previous build left uncommitted in a tracked file included. Leave the choice to the user and touch nothing yourself.

Read the default branch from `origin/HEAD`, and when it is not set, ask the user which branch is the default and stop. When you are on the default branch, create the plan's branch from it and switch to it. When you are already on the plan's branch, stay on it. Note the commit you start from with `git rev-parse HEAD`.

## Building

Start one coding agent with the Agent tool, as a general-purpose agent on the `build_model` model, in the foreground (`run_in_background: false`), so its report comes back as the tool's result and your turn does not end while the slice is being built. Hand it pointers only, never pasted content:

```
Read <absolute path of SLICE.md in this skill's folder> and follow it.
Plan: <plan path>
Slice: <slice id>
Start: <start commit>
Gate: <gate command>
Commit style: <absolute path of the style file>
E2E: <the e2e command>
```

Leave out the `E2E` line when `e2e` is not configured. Wait for its report, and build, fix and commit nothing yourself.

## When the slice is a rework, or there is a review comment

Instead of "Building" and "Challenging the slice", read `REWORK.md` in this skill's folder for a `rework` slice, which carries its note out in place, and `COMMENT.md` for a review comment, which refuses a slice that cannot take one and has the correction made as the commit style says. Each challenges or stops for review as it says.

## Challenging the slice

Once the agent reports the slice built, challenge it once, with both lenses: call the Skill tool with `challenge`, with `<plan path> <slice id> <start>..HEAD` as its argument. Note the commit you are on with `git rev-parse HEAD` first, as `<built>`.

- **Critical and Important defects** go back to the same coding agent, resumed with SendMessage, as the findings' text and the instruction to read `Findings:` in `SLICE.md`. A fact settles a defect, so you do not ask the user about one. It applies them as the commit style says.
- **Critical and Important questions** you keep for the stop.
- **Minor findings**, defects and questions alike, you neither apply nor queue as questions. Keep them for the stop report, where they are listed once, duplicates merged.

Then land the corrections as `FOLD.md` says, with `<start>` as `<base>`.

## When the agent returns a question

When the agent's report starts with `Question:`, it needs a choice the plan does not make, and it has committed nothing for that behaviour. Do not answer it yourself. Put the question to the user as a round, calling the Skill tool with `grilling`, with the agent's recommendation as the recommended answer. Write the answer into the plan's decision log, leaving the edit uncommitted, and resume the same agent with SendMessage as `Answer:` followed by the question and the answer, with the instruction to read `Answer:` in `SLICE.md`. When the answer changes a slice's behaviour, stop and name `/slice` instead.

Start the message that holds a round, for a question or for a wrong premise below, with a line that starts `For retro:` and names the question the planning missed, ahead of `Q1`, because the round ends your turn and nothing you write after it is read as your report.

## When the gate stays red

When the agent reports that the gate stayed red, it has left the red behaviour's attempt uncommitted and the behaviours that went green earlier committed. Fix nothing yourself. Tell the user the failing command, the kind of failure it reports, written as the bold phrase of the matching item below, and the commits already in `<start>..HEAD`, as `git log --oneline --reverse <start>..HEAD` prints them, or that there are none:

- **A defect in its own code:** offer to debug it together, and wait. When the user accepts, resume the same agent with SendMessage and debug with the user.
- **A broken environment:** say what is missing, and stop.
- **A wrong premise:** put the contradiction to the user as a round, calling the Skill tool with `grilling`. Write the answer into the plan's decision log, leaving the edit uncommitted, and resume the same agent with SendMessage as `Premise answer:` followed by the question and the answer, with the instruction to read `Premise answer:` in `SLICE.md`. When the answer changes a slice's behaviour, stop and name `/slice` instead.

## Stopping for review

When the agent reports the slice built, check that the last commit of `git log --oneline <start>..HEAD` is the one that only sets the slice's row to `done`, or, when `git check-ignore -q <plan path>` says the plan is ignored, that the plan's row is `done` and `git rev-parse slices/<feature>/S<n>` is `HEAD`, `<feature>` being the plan's folder name. When `tracker` is `github`, close the slice's issue as `TRACKER.md` says. Then tell the user:

- the slice and its behaviour, in one sentence;
- the branch and the commits, oldest first, as `git log --oneline --reverse <start>..HEAD` prints them;
- the acceptance test that pins the behaviour;
- anything the agent could not verify;
- the queued questions, oldest first, put as one round, calling the Skill tool with `grilling`: every question you must put to the user, whether a challenge's finding, an agent's question or a wrong premise, is appended to the queue as it arises, and any round puts the whole queue;
- the Minor findings, as one list headed `Minor findings` under that round, with duplicates merged and each given an ID in order, `M1`, `M2` and so on, followed by its title and where it is, for the user to pick from. Leave the list out when there are none.

Ask the user to review the commits, and stop. For a plan, `FEATURE.md` says what the stop reports instead.
