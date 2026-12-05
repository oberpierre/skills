# What retro learns from

`/retro <feature>` reads one input: the `## Retro notes` section of the feature's plan, as one `- ` line per note. It reads that section from the plan when the plan is open or ignored, from the plan's history through `git log --all` once the plan is closed, and from the pull request body when the history is gone, finding the pull request by its exact `Plan: docs/work/<feature>/plan.md` line. It derives nothing else from git: no commit messages, no diffs of the decision log and no rework history.

`build` writes the notes as things happen. A round that asks the user about a question the plan missed, or about a wrong premise, opens with a `For retro:` line, and that question becomes a note. A rework's last commit records `- Rework S<n> (<shape>): <note>`, because that commit would otherwise erase the row's Note. A review comment given with `/build S<n> <comment>` is recorded as `- S<n> comment: <comment>` and committed in the same run. Close copies the section into the pull request body after `## Decisions` and before the `Plan:` line, as ADR 0007 describes.

The format is fixed: the heading `## Retro notes` and one `- ` line per note, in the plan and in the pull request body alike.

## Why

Everything `retro` needs to know is where the planning fell short, and git records that badly. A rework's note is cleared by the commit that carries the rework out, a fixup is squashed away under the folding commit styles, and under `arlo` and `plain` every correction is a commit of its own, so nothing tells a lesson apart from a routine fix. A repository that ignores the plan has no history of it at all, and a squash merge followed by a deleted branch leaves none either. Inferring the lessons from history would work only in the cases that need it least.

Writing each note when it happens costs `build` one line at the moment it already knows the planning missed something. One store then survives an ignored plan, a squash merge and a deleted branch alike, and the pull request body is its lasting copy once the plan's history is gone.

The format cannot change cheaply, because plans and pull request bodies already merged carry it, and `retro` reads old features as well as new ones. A change would mean parsing every format that ever shipped.
