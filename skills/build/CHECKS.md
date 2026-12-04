# Before building

Every command of `build` runs the checks it needs from this file and builds nothing until they pass. Name each problem, say what to change, and repair nothing yourself, since a repair would change what the user approved.

## The config

Read `.agents/config.yml`:

- `gate` is the command that checks the whole repository. A commit is made only when it passes.
- `commit_style` names a preset, `arlo`, `arlo-features`, `conventional` or `plain`, which is the file of that name in the `styles` folder beside this skill, or a path to a style file in the repository.
- `build_model` is the model the coding agent runs on, `sonnet` when the key is missing.
- `e2e`, when present, is a command like `gate`.
- `tracker` is `markdown` or `github`, `markdown` when the key is missing.

Stop, naming each problem and the line to add or change, when:

- the file is not valid YAML, or `gate` or `commit_style` is missing;
- `gate` or `e2e` is empty or not a string;
- `commit_style` names neither a preset nor an existing file;
- the style file, or the preset, `extends:` a style that itself extends another;
- `tracker` has any other value;
- `tracker` is `github` and `gh auth status` fails or `gh` is missing.

For any problem but the `gh` check, also say to run `/setup`, which repairs the file. Never guess a value from the repository. An unknown `build_model` cannot be checked in advance, so when the coding agent fails to start on it, stop with that error.

## The plan

Read the plan's slices table and its `**Branch:**` line. Stop, naming each problem and building nothing, when:

- the plan has no `**Branch:**` line or no slices table;
- the table breaks the rules `slice` sets for it, which are a missing column, a status other than `todo`, `done` or `rework`, an id used twice, or a `Blocked by` that names a slice that is not in the table. A `manual:` Acceptance test cell is no break;
- a `rework` row has an empty note;
- the slice named is not in the table;
- `tracker` is `github` and the table has no `Issue` column, and then also name `/slice` to mirror the slices.

A slice named by id must be `todo` or `rework`, and a plan builds every slice that is either.

## The working tree

Run `git status --porcelain --untracked-files=no`, and stop, building nothing, when a file other than the plan has uncommitted changes. The plan is exempt because its uncommitted edits are your own decision-log answers, which the coding agent commits next, and untracked files are exempt because `reset --hard` leaves them alone. Name each file and say to commit, stash or discard the changes, since `reset --hard` would erase them, a red-gate attempt a previous build left in a tracked file included. Touch nothing yourself.

## The branch

Read the default branch from `origin/HEAD`, and when it is not set, ask the user which branch is the default and stop. On the default branch, create the plan's branch from it and switch to it. On the plan's branch, stay. Note the commit you start from with `git rev-parse HEAD`.
