---
name: build
description: Build one slice of a feature's plan, or every remaining slice, test-first and one commit per behaviour behind the gate, challenge the result, then stop for your review.
argument-hint: "[plan] [S<n> [comment]]"
disable-model-invocation: true
---

# Build: $ARGUMENTS

Read `ARGUMENTS.md` first. It says which plan, slice or comment the argument is. Then follow the file for the command:

- `S<n>` alone builds that slice from the feature's plan, with the sections below.
- `S<n>` followed by words is a comment on a built slice and builds nothing: see "When the slice is a rework, or there is a comment".
- A plan alone follows `FEATURE.md`, which builds every remaining slice with the sections below.
- A slice whose Acceptance test cell starts with `manual:` is never built: follow `MANUAL.md` wherever it comes up.
- No argument follows `LIST.md`, which lists the slices and suggests the next one. Skip everything below.

A coding agent writes the slice's code, and you hold its report and nothing else.

The agent instructions file wins over this skill's defaults. When one of its rules conflicts with a step that writes, commits, pushes or files an issue, follow the rule, and ask the user only when following it would leave the step undone.

## Before building

Follow `CHECKS.md`.

## Building

Start one coding agent with the Agent tool, as a general-purpose agent on the `build_model` model, in the foreground (`run_in_background: false`), so its report comes back as the tool's result. Hand it pointers only:

```
Read <absolute path of SLICE.md> and follow it.
Plan: <plan path>
Slice: <slice id>
Start: <start commit>
Gate: <gate command>
Commit style: <absolute path of the style file>
E2E: <the e2e command>
```

Leave out the `E2E` line when `e2e` is not configured.

## When the slice is a rework, or there is a comment

Instead of "Building" and "Challenging the slice", follow `REWORK.md` for a `rework` slice and `COMMENT.md` for a comment. Each challenges and stops for review as it says.

## Challenging the slice

Once the coding agent reports the slice built, note the commit you are on with `git rev-parse HEAD` as `<built>`, then call the Skill tool with `challenge`, with `<plan path> <slice id> <start>..HEAD` as its argument.

- **Critical and Important defects** go back to the same coding agent, resumed with SendMessage as `Findings:` followed by the findings' text, with the instruction to read `Findings:` in `SLICE.md`. A fact settles a defect, so you never ask the user about one.
- **Critical and Important questions** join the queue for the stop.
- **Minor findings**, defects and questions alike, are listed once at the stop, duplicates merged, and neither applied nor queued.

Then land the corrections as `FOLD.md` says, with `<start>` as `<base>`.

## When the coding agent returns a question

When its report starts with `Question:`, it needs a choice the plan does not make, and it has committed nothing for that behaviour. Do not answer it yourself. Put the question to the user as a round, calling the Skill tool with `grilling`, with its recommendation as the recommended answer. Write the answer into the plan's decision log, leaving the edit uncommitted, and resume the same coding agent with SendMessage as `Answer:` followed by the question and the answer, with the instruction to read `Answer:` in `SLICE.md`. When the answer changes a slice's behaviour, stop and name `/slice` instead.

Start the message that holds a round, for a question or for a wrong premise below, with a line that starts `For retro:` and names the question the planning missed, ahead of `Q1`, because nothing you write after a round is read. Append that text without the prefix as a `- ` line under the `## Retro notes` heading at the end of the plan, creating the heading when the plan has none, and leave the edit uncommitted for the coding agent's next commit.

## When the coding agent returns a debug question

When its report starts with `Debug question:`, it is diagnosing a defect and needs something only the user knows. Put the question to the user as a round, calling the Skill tool with `grilling`, with its recommendation as the recommended answer. Write nothing to the decision log and add no `For retro:` line or retro note, because the question is about the defect and not a choice the plan missed. Resume the same coding agent with SendMessage as `Debug answer:` followed by the question and the answer, with the instruction to read `Debug answer:` in `SLICE.md`.

## When the gate stays red

When the coding agent reports that the gate stayed red, it has left the red behaviour uncommitted and the behaviours that went green earlier committed. Fix nothing yourself. Tell the user the failing command, the kind of failure it reports, written as the bold phrase of the matching item below, and the commits already in `<start>..HEAD`, as `git log --oneline --reverse <start>..HEAD` prints them, or that there are none:

- **A defect in its own code:** offer to debug it together, and wait. When the user accepts, resume the same coding agent with SendMessage as `Debug:` followed by the failing command and its output, with the instruction to read `Debug:` in `SLICE.md`.
- **A broken environment:** say what is missing, and stop.
- **A wrong premise:** put the contradiction to the user as a round, calling the Skill tool with `grilling`. Write the answer into the plan's decision log, leaving the edit uncommitted, and resume the same coding agent with SendMessage as `Premise answer:` followed by the question and the answer, with the instruction to read `Premise answer:` in `SLICE.md`. When the answer changes a slice's behaviour, stop and name `/slice` instead.

## Stopping for review

When the coding agent reports the slice built, check that the last commit of `git log --oneline <start>..HEAD` is the one that only sets the slice's row to `done`, or, when `git check-ignore -q <plan path>` says the plan is ignored, that the plan's row is `done` and `git rev-parse slices/<feature>/S<n>` is `HEAD`, `<feature>` being the plan's folder name. When `tracker` is `github`, close the slice's issue as `TRACKER.md` says. Then tell the user:

- the slice and its behaviour, in one sentence;
- the branch and the commits, oldest first, as `git log --oneline --reverse <start>..HEAD` prints them;
- the acceptance test that pins the behaviour;
- anything the coding agent could not verify;
- the queued questions, oldest first, put as one round, calling the Skill tool with `grilling`. A question joins the queue as it arises, whether a challenge's finding, a coding agent's question or a wrong premise, and any round puts the whole queue;
- the Minor findings, as one list headed `Minor findings` under that round, with duplicates merged and each given an ID in order, `M1`, `M2` and so on, followed by its title and where it is, for the user to pick from with `/revise M1 M3`. Leave it out when there are none.

Ask the user to review the commits, and stop. For a plan, `FEATURE.md` says what the stop reports instead.
