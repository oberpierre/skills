# Mirroring slices to GitHub Issues

Each slice's issue only mirrors its row. People who never see the plan read the issues, and the plan is deleted once the feature is merged unless the repository ignores it, so each issue must make sense on its own. Give it a short title in the terms of `GLOSSARY.md`, paraphrasing the row, and open its body with a few plain sentences on what it adds for its users and why. Run these commands through Bash, one call per command, and read each issue's number from the URL `gh issue create` prints.

## Before the first issue

Run `gh repo view --json nameWithOwner`, and when the repository is not the plan's own, such as a fork's parent, ask before creating anything.

## First run: the table has no `Issue` column

Create the feature's parent issue first, titled and described from the plan's summary:

```
gh issue create --title "<title>" --body "<description>"
```

Then create one issue per slice, in the table's order so that a slice's blockers already have numbers, each a sub-issue of the parent:

```
gh issue create --title "<Behaviour>" --body "<body>" --parent <parent> [--blocked-by <n>,<n>]
```

- The title says what the slice adds, from its Behaviour.
- The body is the description, then one line, `Acceptance test: <the Acceptance test cell>`. It names no feature and no slice id, since a slice id repeats in every plan.
- `--blocked-by` lists the issue numbers of the slice ids in Blocked by, and is left out when there are none.

Then close the issue of every `done` slice with `gh issue close <n> --reason completed`.

Add an `Issue` column after `Note`, holding `#<n>` for each slice, and write a `` **Issue:** #<parent> `` line under the plan's `**Branch:**` line. The parent stays open until `/close` closes the plan.

## Later runs: the table has an `Issue` column

Find an issue only by the number in the plan, the slice's `Issue` cell or the `**Issue:**` line, never by searching GitHub.

- A slice this run changed keeps its issue: rewrite its title and body from the new row as on the first run, with `gh issue edit <n> --title "<title>" --body "<body>"`.
- A slice this run added gets an issue as on the first run, a sub-issue of the parent, and its number in the `Issue` column.
- Leave every other issue as it is, even when it differs from its row, since this run did not change that slice.
