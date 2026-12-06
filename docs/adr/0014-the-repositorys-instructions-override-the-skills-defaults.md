# The repository's instructions override the skills' defaults

These skills ship opinionated defaults: `/close` pushes, and `setup`, `slice` and `grill` write files and file issues. The agent instructions file of the repository the skills run in, whichever of `AGENTS.md`, `CLAUDE.md` or `.claude/CLAUDE.md` the harness loads, wins over those defaults. Every skill that writes, commits, pushes or files issues follows a rule there that conflicts with one of its steps, and asks the user only when following the rule would leave the step undone.

`.agents/config.yml` holds only the values the skills consume to run: the gate, the commit style, the tracker and the standards. A rule that binds every agent, such as "never push", belongs in the agent instructions file, where a human or another tool reads it as well. A `push:` key in the config was rejected for that reason.

## What it means for `build`

At close, pushing stays the default, since Claude Code and Codex push by default. When the agent instructions file forbids pushing, close does everything that touches no remote first: it closes the slice issues and writes the pull request body to `PR_BODY.md` in the repository's git directory, as `git rev-parse --git-dir` names it, since a linked worktree's `.git` is a file. It then asks whether it may push, because opening the pull request is the step the rule leaves undone. On a yes it pushes and opens the pull request, and on a no it stops with the body in that file and prints the `git push` and `gh pr create --body-file` commands for the user to run. The issues it closed stay closed. When the branch is also on `origin` with an identical tree, so that close would ask about a force-push too, it asks one question covering the force-push of the folded branch, the push of the unfolded branch and no push, because they are one decision.

## Why

The first feature built end to end with these skills closed by pushing against a repository that said "Commit, never push", and committed files its `docs/` keeps untracked. Each skill had followed its own default, and nothing told it that the repository's own rule came first.

The agent instructions file is already loaded by every coding agent before a skill runs, so the skills need no step to find it. One line in each affected skill names the precedence, and the push at close, where the conflict was found, states the question and the stop.

## Note, 2026-12-06

Pushing at close was a step of `build`. It is a step of the skill `/close`, which follows the rule above unchanged.
