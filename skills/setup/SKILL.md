---
name: setup
description: Set up a repository for these skills by proposing its gate, commit style, tracker, e2e command and standards for you to confirm in one round, then writing the config, running the gate once and committing.
disable-model-invocation: true
---

# Setup

Find what the repository shows about how it is built, then put every proposal to the user as one round, and write nothing before the answers.

## Outside a repository

Run `git rev-parse --is-inside-work-tree` first. When it fails or prints anything but `true`, as it does inside `.git` or a bare repository, stop and say that setup needs a git repository, since there is no history to read a style from and nothing for `build` to commit to, and that the user can run `git init` and then `/setup` again. Write nothing.

## Finding the proposals

Propose these keys of `.agents/config.yml`, each from evidence in the repository, never from a guess:

- `gate`, the command that checks the whole repository. Look in a CI workflow, the scripts of `package.json`, a `Makefile`, Bazel files, a pre-commit hook and a gate script such as `scripts/gate.sh`, and name the file the command came from beside it. A gate nobody confirmed would earn validated markers, so propose none when nothing shows one, and ask for it instead.
- `commit_style`, the preset of `build`'s `styles` folder closest to the commit history, or `conventional` when the repository has no commits yet. Read the subjects with `git log`. When they follow a preset and also a rule it lacks, such as a ticket id after the intention letter, propose a repository style file at `.agents/commit-style.md` instead, naming that rule. Its `extends:` names the preset's base when the preset itself extends another, as `arlo-features` extends `arlo`, and restates the preset's own rules, because `build` refuses an `extends:` two levels deep.
- `tracker`, `github` when `origin` is on github.com and `gh auth status` succeeds, and `markdown` otherwise. A logged-in `gh` is no reason for `github` when `origin` is on another host, because `gh issue create` finds a repository's issues through a GitHub remote. Run `gh auth status` and read `origin`, so the reason you give is what you saw.
- `standards`, the Markdown files that state coding rules, such as `CONTRIBUTING.md` or `docs/standards*`. List each one in the question so the user picks which ones count. Leave out a README or any file that only describes the project, and linter configs, since they are not Markdown files of rules. Leave the key out of the round when no file states rules.
- `e2e`, the command of a Playwright or Cypress script, read from `package.json` or the tool's config file, and name that source beside it. The user may enter a command of their own in the answer. Leave the key out of the round when nothing is found.

Also propose the agent instructions file, which is no key of the config, so that setup edits the file the repository already uses. Look for the root `CLAUDE.md`, `.claude/CLAUDE.md` and `AGENTS.md`, where a `CLAUDE.md` that only imports `AGENTS.md` stands for `AGENTS.md`. When one exists, recommend the first in that order wherever it is, `.claude/CLAUDE.md` included, and say that it is the existing one. When none exists, ask which to create and recommend the pair: `AGENTS.md` only, `CLAUDE.md` only, or `AGENTS.md` with a `CLAUDE.md` that only imports it as `@AGENTS.md`. `AGENTS.md` is the file most coding agents read, and Claude Code reaches it through the import.

When `.agents/config.yml` already exists, read it and make each question recommend that key's current value, saying it is the current one, since a rerun usually changes one key. Name a finding that differs from the current value as an alternative, and recommend it never. Put a question for each key the file holds, and for each proposed key it lacks.

## Repairing a config

When `.agents/config.yml` exists, check it before proposing, against the checks `build` makes on it: the file is valid YAML, `gate` and `commit_style` are present, `gate` and `e2e` are non-empty strings, `commit_style` names a preset in `../build/styles/` beside this skill or an existing file, a style file that `commit_style` names does not extend one that itself extends another, and `tracker` is `markdown` or `github`. A logged-out or missing `gh` is no part of it, since that breaks the environment and not the config, and changing the tracker to `markdown` would quietly change the user's choice. When one fails, you are repairing. No argument asks for it, since the user runs one command whatever state the file is in.

Open the round's reply with the problem: the parser's message and the line that causes it, which a parser often reports as the line after the fault, or the failing key and the check it fails. Show the corrected file in full in that reply, ahead of the questions, keeping every key and comment you can read. A repair is a rerun with fixes, so each question recommends the corrected value and says so: a key that passes is called current and stays as it is, and a key that fails is called corrected, fixed to what it was meant to say, or proposed from the repository as above when it says nothing usable. Put a question for every key the corrected file holds, and for each proposed key it lacks. A style file that extends two levels is repaired in place, extending the base and restating the middle preset's rules as above, and keeps the rules the user wrote.

Run no command that changes the repository, and never run the gate or the `e2e` command, since running the gate is a later step and an end-to-end suite often needs services that are not running now.

## The round

Call the Skill tool with `grilling`, with these proposals as its argument, and reply with one round: a question per proposed key, titled by the key, each recommending its proposal and the file or fact it came from, and last a question titled `agent instructions file`. Then stop.

## After the answers

When the user has answered the round and the answers change nothing in an existing config, because each one keeps the current value, none adds a key and the agent instructions file exists, say so, then write nothing, run no gate and commit nothing. Otherwise write and commit, in this order:

1. Write `.agents/config.yml` with the keys the user confirmed and no other. When the file exists, edit it in place and change only the keys the answers change, keeping its comments and key order, and append a key it lacks at the end, and when repairing, also correct the line that made it invalid. Write `build_model` only when the answer names a model, and write an optional key only when it has a value. Write `standards` as a YAML list holding only the paths the user picked, and `e2e` as the command the user confirmed or entered, which you never run. When the confirmed `commit_style` is a repository style file, write it to `.agents/commit-style.md` with `extends:` as its first line, naming the preset's base, then the preset's own rules restated and the rule the history follows, and name that path as `commit_style`.
2. Run the confirmed `gate` once, and report whether it passed. Run it no second time, whatever it prints. When it failed, keep the key in the config and warn that `build` cannot commit until the gate is green.
3. Edit the agent instructions file the user confirmed, and no other, since a second would split the Gotchas budget. When none exists, create what the user chose, and for the pair write the pointer and the Gotchas section into `AGENTS.md` and make `CLAUDE.md` hold only `@AGENTS.md`. Give it one line pointing at `.agents/config.yml` unless it already mentions that path, and a `## Gotchas` section whose first line states a budget of 40 lines. When the file has a `## Gotchas` section, keep its entries, and keep a budget it already states. Add the budget line as the section's first line only when it states none.
4. Read the chosen commit style, which is the repository style file or a preset in `../build/styles/` beside this skill, and the style it `extends:`, and commit exactly the files you wrote or edited, naming each path and leaving any other change alone, as one commit on the branch that is checked out. Use the style's notation with every field it requires, and its validated marker only when the style has one and the gate passed, since the marker would claim a green gate that did not happen. When a pre-commit hook rejects the commit, stop with the files staged, say the reason the hook printed, and make no second attempt. Never pass `--no-verify`.
