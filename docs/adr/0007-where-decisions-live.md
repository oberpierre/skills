# Where decisions live

Each feature has a plan at `docs/work/<feature>/plan.md`, holding its slices, their status, and a decision log. A decision goes into that log by default. It is promoted to an ADR in `docs/adr/` only when all three hold: it is hard to reverse, it would surprise a later reader, and it was the result of a real trade-off between alternatives.

The plan is committed on the feature branch with the first slice, unless the repository ignores `docs/work/`, and it is the source of truth for `build` whichever tracker is configured. When the last slice is done and the user has reviewed and approved it, `build` closes it. It suggests the logged decisions that now meet the bar for an ADR, each with its reason, and promotes the ones the user picks, since whether a decision would surprise a later reader is the user's judgement (ADR 0001). It opens the pull request body, or the merge commit's message when there is no pull request, with a summary of one or two sentences, then `## Decisions` holding only the logged decisions a reviewer reading the diff would ask whether they are intended. It leaves out the decisions about how the work was run, such as the order of slices, who built them, rework rounds and the shape of commits, because the diff shows none of them, and it turns a link to a file the branch does not track into plain text, because the reader cannot open it. Then it deletes the plan in a final commit written in the configured commit style, such as `. d Close the <feature> plan`, before it lands the branch. When `origin` is on GitHub and `gh` is logged in, it pushes the branch and opens the pull request. Otherwise it merges the branch into the default branch locally with `--no-ff`, with the decisions in the merge message, whose first line is written in the configured commit style, and pushes nothing. Under `tracker: github` it then closes the parent issue itself with `gh issue close`, since no pull request body will. The plan stays readable in the branch's history.

A repository that ignores the plan keeps it as a local file that never reaches the remote, and `git check-ignore` tells `build` which case it is in. Then `build` sets a slice's row to `done` only in that local plan and commits nothing for it, and marks the slice's last commit with a local branch `slices/<feature>/S<n>`, `<feature>` being the plan's folder name. A slice is built when its row is `done` and its branch exists. A slice's commits run from the nearest ancestor slice branch to its own, which holds when slices are built out of order, or from the merge-base with the default branch when there is none. Every rebase `build` runs passes `--update-refs`, so the branches follow the commits they mark. A revert deletes its slice's branch, a squash deletes the absorbed slices' branches and moves the surviving one to the squashed commit, and a rebuild moves its slice's branch to the new last commit. The branches are never pushed, since `build` pushes only the feature branch. At close, `build` leaves an ignored plan in place, since it never reaches the remote and holds the only copy of the log, writes an ADR whose path is ignored without committing it, and deletes the slice branches after the branch's last commit, before it pushes or merges.

`GLOSSARY.md` holds the project's domain language and nothing else: one entry per term, with the words to avoid. It is committed. A project that wants it local adds it to `.gitignore` by hand, and no configuration key exists for that.

Surprises about tools and the codebase go into a `## Gotchas` section of the agent instructions file (`CLAUDE.md` or `AGENTS.md`), under a line budget the section states.

The tracker is local Markdown by default, meaning the plan alone. GitHub Issues is an option when `setup` finds `gh` available, and it mirrors the plan: one issue per slice, with native blocking links, closed when the slice is done and linked from the pull request. The slices' issues are sub-issues of one parent issue for the feature, which the pull request body closes with `Closes #<parent>` when it merges, or which `build` closes after a local merge. The decision log and the slices' status stay in the plan.

## Why

An ADR for every decision more than one unit of work depends on produces dozens of them, and a reader can no longer tell which ones matter. Requiring all three conditions keeps out the ordinary choices a reader would make anyway, which no reader needs explained. The plan's log keeps a feature's decisions next to the slices that use them, and promotion keeps the ADR directory for what outlives the feature.

A glossary makes names in code, tests and conversation agree, and an agent that shares the project's vocabulary needs fewer words to say the same thing.

Notes the agent always loads compete for one budget, and one section of the agent instructions file makes their cost visible where it is paid.

An issue tracker is good at showing progress and blocked work, and bad at state that `build` rewrites, such as a slice's status during a rework. Keeping that state in one file means two stores cannot disagree. A slice's commits are found from the plan's history, or from the slice branches when the plan is ignored and has no history, only while the branch is unmerged, since a squash or rebase merge gives them new identities, so the plan has served its purpose once the branch merges. Its decisions are what outlive it, which is why they move before it is deleted. Issues record what each slice did, and they do not record why.

The plan is closed only once the user has approved the last slice, not as soon as it is built: review is when rework is found, and a rework needs the plan. The parent issue closes when the pull request merges, because a feature is done when it is merged.

Local Markdown works offline and in repositories that keep agent material out of version control, which suits solo projects better than a tracker does.

An ignored plan gets branches rather than a trailer in each commit's message, because a trailer would name a plan that no longer exists once it is closed, and slice ids repeat between plans. Stacked branches are git's own mechanism for marking where one unit ends, and `--update-refs` keeps them in step with a rewrite.

## Note, 2026-12-03

This used to say that `build` wrote every decision not promoted into the pull request body or merge message as the log wrote it. That put process decisions and links nobody could open in front of a reviewer, who needs only the choices the diff leaves them to question.
