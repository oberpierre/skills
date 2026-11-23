---
name: setup
description: Set up a repository for these skills by proposing its gate, commit style and tracker for you to confirm, in one round.
disable-model-invocation: true
---

# Setup

Find what the repository shows about how it is built, then put every proposal to the user as one round, and write nothing before the answers.

## Finding the proposals

Propose these keys of `.agents/config.yml`, each from evidence in the repository, never from a guess:

- `gate`, the command that checks the whole repository. Look in a CI workflow, the scripts of `package.json`, a `Makefile`, Bazel files, a pre-commit hook and a gate script such as `scripts/gate.sh`, and name the file the command came from beside it. A gate nobody confirmed would earn validated markers, so propose none when nothing shows one, and ask for it instead.
- `commit_style`, the preset of `build`'s `styles` folder closest to the commit history, or `conventional` when the repository has no commits yet.
- `tracker`, `markdown`. A logged-in `gh` is no reason for `github` when `origin` is not on github.com, because `gh issue create` finds a repository's issues through a GitHub remote. Run `gh auth status` and read `origin`, so the reason you give is what you saw.
- `e2e` and `standards`, only from what the repository shows. Leave a key out of the round when nothing is found, rather than asking for a value.

Run no command that changes the repository, and never run the gate, since running it is a later step.

## The round

Call the Skill tool with `grilling`, with these proposals as its argument, and reply with one round: a question per proposed key, titled by the key, each recommending its proposal and the file or fact it came from. Then stop.
