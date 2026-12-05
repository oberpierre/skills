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

`$ARGUMENTS` names the feature, which is the folder `docs/work/<feature>/`. Read `## Retro notes` from `docs/work/<feature>/plan.md`, its history and the body of the pull request that closed it, and from nothing else, since `build` records every lesson there as one `- ` line, and derive no input from the commits.

When the file is missing from the working tree, the plan is closed and its history holds it. Find the last commit that added or changed it with `git log --all -n 1 --diff-filter=AM --format=%H -- docs/work/<feature>/plan.md`, and read the file at that commit with `git show`. A plain `git log` misses it, because a closed plan's branch is often not the one checked out.

When the history holds no plan either, the plan was squash merged and its branch deleted, and the pull request that closed it carries the notes. Run `gh pr list --state all --search '"Plan: docs/work/<feature>/plan.md" in:body' --json number,body`, and take only the pull request whose body holds a line that is exactly `Plan: docs/work/<feature>/plan.md`, since the search also returns a pull request whose path only starts the same way. Read the `- ` lines under its `## Retro notes`.

When `gh` is missing, or no pull request matches, there is nothing to read: say so, naming `gh` as missing when it is, and name where you looked, which is the working tree path, the history of that path and the pull request search, then stop.

## Proposing

Take each note as a lesson about where the planning or the checks fell short, and propose the smallest change to the environment that would have caught it. A lesson that is a fact the next agent would trip on becomes a gotcha, one that is a rule becomes a line in a file listed under `standards` in `.agents/config.yml`, one that a different value of a key in `.agents/config.yml` would have caught becomes a proposal to change that value, one that only code would have caught, such as a lint rule or a gate script, becomes a proposal that names `/grill` to plan it, and one that a change to these skills would have caught becomes a proposal to file an issue for `oberpierre/skills`. Merge notes that share a cause into one proposal.

Before proposing a change to `.agents/config.yml`, call the Skill tool with `is-config-sane`. When the file is missing or it reports a problem, propose no config change and say to run `/setup`, which repairs a bad config.

The gotchas live in the `## Gotchas` section of the agent instructions file the repository already uses, which is `CLAUDE.md`, `.claude/CLAUDE.md` or `AGENTS.md`, where a `CLAUDE.md` that only imports `AGENTS.md` stands for it. The section's first line states its budget in lines. The budget counts the section's lines below its heading, blank lines excepted, the budget line included. Total every gotcha the round proposes, and when the total would take the section over the budget, propose in the same round which entries to merge or drop, enough to bring it back within, quoting each one, so that the user answers once. When the file has no such section, propose creating it with a budget of 40 lines. Say when the notes hold nothing to propose, and stop.

## The round

Call the Skill tool with `grilling`, with these proposals as its argument, and reply with one round: a question per proposal, titled by the lesson, quoting the note it came from and recommending the change. Then stop.

## After the answers

Apply the accepted proposals that change a gotcha, a standards file or a value in `.agents/config.yml`, and nothing else. Make each merge or drop the user chose before adding the gotcha, so that the section stays within its budget. Leave every file uncommitted and unstaged, since a person reviews what lands, and end by naming each file you changed. Write no code for an accepted check that needs it, and name `/grill` as the way to plan it, since code in the gate deserves a slice, an acceptance test and a challenge. For an accepted change to these skills, print a drafted issue for `oberpierre/skills` with a title and a body, ready to file, and never run `gh issue create`, since filing publishes it and the consuming project does not own the skills. Skip a proposal the user declined.

Write the changed config to `.agents/config.yml.new` first, and call the Skill tool with `is-config-sane`, naming that copy. Move it over `.agents/config.yml` only when it reports `sane`, and delete it otherwise, since a config that fails would stop `build`. When it reports a problem, drop that proposal and say why in the reply. After a change to `gate`, run the new gate once and report its result.
