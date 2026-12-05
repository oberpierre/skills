---
name: retro
description: Turn what a feature taught into proposed improvements to the environment, read from the retro notes of its plan, put to you as one round.
argument-hint: <feature>
disable-model-invocation: true
---

# Retro

Read the feature's retro notes, put every proposal to the user as one round, and write nothing before the answers. The agent instructions file wins over this skill when one of its rules conflicts with a step.

## Finding the notes

`$ARGUMENTS` names the feature, the folder `docs/work/<feature>/`. `build` records each lesson as one `- ` line under `## Retro notes` in `plan.md`. Read those lines from the first of these that has the plan, and from nothing else:

1. The working tree, at `docs/work/<feature>/plan.md`.
2. The history, for a closed plan. Run `git log --all -n 1 --diff-filter=AM --format=%H -- docs/work/<feature>/plan.md` and `git show` the file at that commit.
3. The pull request that closed it, for a squash-merged plan. Run `gh pr list --state all --search '"Plan: docs/work/<feature>/plan.md" in:body' --json number,body` and take only the pull request whose body has a line exactly `Plan: docs/work/<feature>/plan.md`, never one whose path merely starts the same.

When none has it, or `gh` is missing, name where you looked (the three above, and `gh` when it is the missing one) and stop.

## Proposing

For each note, propose the smallest change to the environment that would have caught the lesson. The change depends on the lesson:

- A fact the next agent would trip on: a gotcha.
- A rule: a line in a file listed under `standards` in `.agents/config.yml`.
- A lesson a different value of a config key would have caught: a change to that value. Call the Skill tool with `is-config-sane` first, and when the file is missing or it reports a problem, propose no config change and say to run `/setup`.
- A lesson only code would have caught, such as a lint rule or a gate script: a proposal that names `/grill` to plan it.
- A lesson a change to these skills would have caught: a proposal to file an issue for `oberpierre/skills`.

Merge notes that share a cause into one proposal. When the notes hold nothing to propose, say so and stop.

Gotchas go in the `## Gotchas` section of the agent instructions file (`CLAUDE.md`, `.claude/CLAUDE.md` or `AGENTS.md`, where a `CLAUDE.md` that only imports `AGENTS.md` stands for it). The section's first line states its budget in lines, which counts every non-blank line below the heading, that line included. When the gotchas the round proposes would take the section over budget, propose in the same round which entries to merge or drop, quoting each, so the user answers once. When the file has no such section, propose creating it with a budget of 40 lines.

## The round

Call the Skill tool with `grilling`, with the proposals as its argument. Reply with one round, a question per proposal titled by the lesson, quoting its note and recommending the change, then stop.

## After the answers

Skip each declined proposal. Apply the accepted ones that change a gotcha, a standards file or a config value, and nothing else. Leave every file uncommitted and unstaged, and end by naming each file you changed.

- **Gotchas:** make each chosen merge or drop before adding the gotcha, so the section stays within budget.
- **Config:** write the changed config to `.agents/config.yml.new` and call the Skill tool with `is-config-sane`, naming that copy. When it reports `sane`, move it over `.agents/config.yml`. Otherwise delete it, drop that proposal and say why in the reply. After a change to `gate`, run the new gate once and report its result.
- **A check that needs code:** write none, and name `/grill` to plan it.
- **A change to these skills:** print a drafted issue for `oberpierre/skills`, a title and a body, and never run `gh issue create`.
