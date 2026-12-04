---
name: retro
description: Turn what a feature taught into proposed improvements to the environment, read from the retro notes of its plan, put to you as one round.
argument-hint: <feature>
disable-model-invocation: true
---

# Retro

Read what the feature's plan recorded under `## Retro notes`, then put every proposal to the user as one round, and write nothing before the answers.

The agent instructions file wins over this skill's defaults: when one of its rules conflicts with a step, follow the rule.

## Finding the notes

`$ARGUMENTS` names the feature, which is the folder `docs/work/<feature>/`. Read `## Retro notes` from `docs/work/<feature>/plan.md` and nothing else, since `build` records every lesson there as one `- ` line, and derive no input from the commits.

When the file is missing from the working tree, the plan is closed and its history holds it. Find the last commit that added or changed it with `git log --all -n 1 --diff-filter=AM --format=%H -- docs/work/<feature>/plan.md`, and read the file at that commit with `git show`. A plain `git log` misses it, because a closed plan's branch is often not the one checked out.

When the history holds no plan either, say where you looked and stop.

## Proposing

Take each note as a lesson about where the planning or the checks fell short, and propose the smallest change to the environment that would have caught it. Merge notes that share a cause into one proposal. Say when the notes hold nothing to propose, and stop.

## The round

Call the Skill tool with `grilling`, with these proposals as its argument, and reply with one round: a question per proposal, titled by the lesson, quoting the note it came from and recommending the change. Then stop.
