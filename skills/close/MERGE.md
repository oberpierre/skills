# Landing as a local merge

A merge message's summary is one or two sentences saying what the feature does, taken from the plan's opening paragraph, since a merge message is read as plain text and a diagram does not render there. It carries neither the retro notes nor the `Plan:` line, since a `--no-ff` merge keeps the plan's history.

1. Switch to the default branch and run `git merge --no-ff <branch>` with a message whose first line is written in the configured commit style, as the plan-deleting commit is, with the intention that fits and a summary naming the feature, and whose body is the summary followed by `## Decisions` and the decisions kept. Never fast-forward, and push nothing: not the branch and not the default branch, since nobody has asked for the default branch to be published.
2. When `tracker` is `github`, close the parent issue and each slice issue still open, as `ISSUES.md` says.

Report the merge commit, each slice issue you closed by number, the decisions promoted, and that the plan stays readable in the branch's history, or with an ignored plan, that it stays in place.
