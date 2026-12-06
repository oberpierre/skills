# Before building

Run the checks the command needs, and build nothing until they pass. Name each problem and say what to change. Repair nothing yourself, since a repair would change what the user approved.

## The config

Call the Skill tool with `is-config-sane`. When it reports a problem, stop, name each with its line and say to run `/setup`. Then read the keys:

- `gate` is the command that checks the whole repository. Commit only when it passes.
- `commit_style` names a preset, `arlo`, `arlo-features`, `conventional` or `plain`, which is the file of that name in the `styles` folder beside this skill, or a path to a style file in the repository.
- `build_model` is the model the coding agent runs on, `sonnet` when the key is missing.
- `e2e`, when present, is a command like `gate`.
- `tracker` is `markdown` or `github`, `markdown` when the key is missing.

Stop, naming the problem, when `tracker` is `github` and `gh auth status` fails or `gh` is missing, since `/setup` cannot repair the environment. When the coding agent fails to start on an unknown `build_model`, stop with that error.

## The plan

Read the plan's slices table and its `**Branch:**` line. Stop, naming each problem, when:

- the plan has no `**Branch:**` line or no slices table;
- the table breaks the rules `slice` sets for it, which are a missing column, a status other than `todo`, `done` or `rework`, an id used twice, or a `Blocked by` that names a slice that is not in the table. A `manual:` Acceptance test cell is no break;
- a `rework` row has an empty note;
- the slice named is not in the table;
- `tracker` is `github` and the table has no `Issue` column, and then also name `/slice` to mirror the slices.

A slice named by id must be `todo` or `rework`, and a plan builds every slice that is either.

## The working tree

Run `git status --porcelain --untracked-files=no`, and stop when a file other than the plan has uncommitted changes. The plan is exempt because its uncommitted edits are your own decision-log answers, and untracked files are exempt because `reset --hard` leaves them alone. Name each file and say to commit, stash or discard the changes, since `reset --hard` would erase them. Touch nothing yourself.

## The branch

Read the default branch from `origin/HEAD`, and when it is not set, ask the user which branch is the default and stop. On the default branch, create the plan's branch from it and switch to it. On the plan's branch, stay. Note the commit you start from with `git rev-parse HEAD`.
