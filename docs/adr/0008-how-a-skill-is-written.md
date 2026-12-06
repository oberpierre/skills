# How a skill is written

**Invocation.** A skill that has side effects or needs the user is user-invoked, with `disable-model-invocation: true`, and its description is written for a person browsing the `/` menu. A skill that holds a discipline or reference worth applying unasked is model-invoked, and its description says when to use it. A skill can call only model-invoked skills, so anything another skill composes is model-invoked.

User-invoked: `setup`, `grill`, `slice`, `build`, `close`, `revise`, `retro`, `wait-what`. Model-invoked: `grilling`, `challenge`, `tdd`, `is-config-sane`, `pr`, `prototype`, `diagnosing-bugs`.

**Composition.** A skill calls another with an explicit instruction, "Call the Skill tool with `tdd`", one skill per call. It never links into another skill's folder, since material a skill owns is reached by calling that skill. The commit-style presets in `build/styles/` are the exception, being data that any skill may read. Two skills that must each work on their own may each state a step they both run, written for that skill, because neither can call the other, whereas one skill still states a rule once. A called skill shares the caller's context, so a step that needs a fresh one dispatches a subagent instead, handing it pointers rather than pasted content.

**Size.** A `SKILL.md` stays under about 100 lines, and detail goes into sibling files that the skill reads when it needs them. Repository specifics never appear in a skill: they come from `.agents/config.yml`.

**Description.** A model-invoked skill's description says what the skill does and when to use it, in third person, with the trigger words first. Where two skills could be confused, it also says when not to use it, as `tdd` points to `diagnosing-bugs` for a defect whose cause is unknown. A user-invoked skill's description is not held to that and stays written for a person browsing the `/` menu.

**One job.** A skill does one job. A second job that has its own trigger becomes a second skill.

**Reference files.** Every sibling file is linked from `SKILL.md`, and one may link another that `SKILL.md` also links, so none sits more than one hop away. The exception is `build/styles/`, which holds data and is read rather than followed. A reference file over 100 lines opens with a table of contents, which lets the agent see its scope when it reads only part of it.

**Scripts.** A script handles its own errors rather than leaving them to the agent. It gives each constant a reason, since a number the author cannot justify is one the agent cannot choose. The skill says whether the agent runs the script or reads it.

**No history.** A skill states a rule once and never the incident that produced it. The incident goes into an ADR in this repository.

**Claude Code mechanisms.** `argument-hint` shows a skill's arguments in the `/` menu, `$ARGUMENTS` carries what the user typed, a `` !`command` `` line injects live state when the skill loads, and `model` routes reasoning-heavy skills to a stronger model.

**Reading what the user typed.** A skill reads its arguments for what the user means rather than as a strict grammar, and acts on any argument that has only one reading. It asks only when two readings would do different things or a reading would be a guess. Exact instructions are kept for the steps that commit, rewrite history, push or file issues.

**Writing.** A skill says only what the agent does not already know, and each paragraph is tested against its token cost: a line the agent would follow without it is cut. One term names one concept throughout. Steps are imperative, each with its inputs and outputs explicit. A step gives one default with an escape hatch rather than a menu of options, and an exact command appears only where the operation is fragile.

## Why

The split by invocation keeps a skill that commits or pushes from firing because a conversation resembled its description. An explicit instruction to call the Skill tool is followed more reliably than a skill name left in prose.

Instructions that carry their incidents grow with every incident and get skimmed as a result. A rule stated once and justified elsewhere stays short enough to be read in full on every run.

A user types to an agent, not a parser, so a strict grammar for arguments only costs the user a rerun when the intent was already clear. Anthropic's guidance matches specificity to fragility: reading the argument is an open field, and the steps with side effects are the narrow bridge.

The writing guidance follows what the organisations that make the coding agents publish: Anthropic's skill best practices, OpenAI's Codex skills and AGENTS.md documentation, and GitHub's Copilot custom-instructions guidance. They have done the research, so a choice that cites it needs no fresh justification.

## Note, 2026-12-05

The writing guidance lacked what the vendors publish about a description (what it says, third person, trigger words first, and when not to use the skill), one level of reference files with a table of contents past 100 lines, scripts that handle their own errors and justify their constants and are named as run or read, and one job per skill. A skill rewritten against the older text could comply with all of it and still be hard to trigger or to navigate.

## Note, 2026-12-06

The reference-file rule said a sibling is never linked from another sibling, which would have made `build` restate shared steps such as its checks in every command, whereas the vendors' concern is a deep chain an agent reads only partly. The Composition rule also lacked a way for two skills that must each work on their own to share a step without one calling the other.
