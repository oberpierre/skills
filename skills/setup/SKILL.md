---
name: setup
description: Set up a repository for these skills by proposing its gate, commit style, tracker, e2e command and standards for you to confirm in one round, then writing the config, running the gate once and leaving the files uncommitted for you to review.
disable-model-invocation: true
---

# Setup

Find what the repository shows about how it is built, put every proposal to the user as one round, and write nothing before the answers.

The agent instructions file wins over this skill: when one of its rules conflicts with a step that writes, commits, pushes or files an issue, follow the rule, and ask the user only when following it would leave the step undone.

## Outside a repository

Run `git rev-parse --is-inside-work-tree`. When it fails or prints anything but `true`, write nothing and stop. Say that setup needs a git repository, and that the user can run `git init` and then `/setup` again.

## Finding the proposals

Propose these keys of `.agents/config.yml`, each from evidence in the repository and with its source named beside it:

- `gate`, the command that checks the whole repository. Look in a CI workflow, the scripts of `package.json`, a `Makefile`, Bazel files, a pre-commit hook and a gate script such as `scripts/gate.sh`. When nothing shows one, propose none and ask for it.
- `commit_style`, the preset of `build`'s `styles` folder closest to the commit history in `git log`, or `conventional` when there are no commits. When the subjects follow a preset and also a rule it lacks, propose a repository style file at `.agents/commit-style.md` instead and name that rule. Its `extends:` names the preset's base when the preset itself extends another, as `arlo-features` extends `arlo`, and it restates the preset's own rules, because `build` refuses an `extends:` two levels deep.
- `tracker`, `github` when `origin` is on github.com and `gh auth status` succeeds, and `markdown` otherwise. Run `gh auth status` and read `origin`, because `gh issue create` finds issues only through a GitHub remote.
- `standards`, the Markdown files that state coding rules, such as `CONTRIBUTING.md` or `docs/standards*`. List each one so the user picks which count. Leave out a README, any file that only describes the project and linter configs. Leave the key out of the round when no file states rules.
- `e2e`, the command of a Playwright or Cypress script, read from `package.json` or the tool's config file. The user may enter a command of their own. Leave the key out of the round when nothing is found.

Also propose the agent instructions file, which is no key of the config. Look for the root `CLAUDE.md`, `.claude/CLAUDE.md` and `AGENTS.md`, where a `CLAUDE.md` that only imports `AGENTS.md` stands for `AGENTS.md`. When one exists, recommend the first in that order wherever it is, and say that it is the existing one. When none exists, offer `CLAUDE.md` alone or `AGENTS.md` with a `CLAUDE.md` that only holds `@AGENTS.md`, and recommend the pair, since most coding agents read `AGENTS.md`. Offer no `AGENTS.md` alone, because Claude Code reads it only through that import.

When `.agents/config.yml` exists, read it and make each question recommend that key's current value, saying it is the current one. Name a finding that differs as an alternative and never recommend it. Put a question for each key the file holds and each proposed key it lacks.

## Repairing a config

When `.agents/config.yml` exists, call the Skill tool with `is-config-sane` before proposing. When it reports a problem, you are repairing, and no argument asks for it.

Open the round's reply with each problem and its line, then show the corrected file in full ahead of the questions, keeping every key and comment you can read. Each question recommends the corrected value and says which it is: a key that passes is current and stays, and a key that fails is corrected to what it was meant to say, or proposed from the repository when it says nothing usable. A style file that extends two levels is repaired in place by extending the base and restating the middle preset's rules, and it keeps the rules the user wrote.

Run no command that changes the repository. Never run the gate or the `e2e` command here: the gate runs after the answers, and an end-to-end suite often needs services that are not running.

## The round

Call the Skill tool with `grilling`, with these proposals as its argument, and reply with one round: a question per proposed key, titled by the key and recommending its proposal with its source, and last a question titled `agent instructions file`. Then stop.

## After the answers

When every answer keeps an existing config's current value, none adds a key and the agent instructions file exists, say so, write nothing and run no gate. Otherwise do these in order:

1. Write `.agents/config.yml` with the confirmed keys and no other. When the file exists, edit it in place, changing only the keys the answers change, keeping its comments and key order, appending a missing key at the end and, when repairing, correcting the line that made it invalid. Write `build_model` only when the answer names a model, and an optional key only when it has a value. Write `standards` as a YAML list of the picked paths and `e2e` as the confirmed or entered command, which you never run. When the confirmed `commit_style` is a repository style file, write it to `.agents/commit-style.md` with `extends:` as its first line, then the preset's own rules and the rule the history follows, and name that path as `commit_style`.
2. Run the confirmed `gate` once, whatever it prints, and report whether it passed. When it failed, keep the key and warn that `build` cannot commit until the gate is green.
3. Edit the agent instructions file the user confirmed and no other. When none exists, create what the user chose, and for the pair write the pointer and the Gotchas section into `AGENTS.md` and make `CLAUDE.md` hold only `@AGENTS.md`. Give the file one line pointing at `.agents/config.yml` unless it already mentions that path, and a `## Gotchas` section whose first line states a budget of 40 lines. When the section exists, keep its entries and any budget it states, and add the budget line first only when it states none.
4. Leave every file you wrote or edited uncommitted and unstaged. End by reporting the gate's result and naming each file by path as ready to review and commit.
