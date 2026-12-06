# Closing issues

Only when `tracker` is `github`. The plan is the source of truth and an issue only mirrors its row, so find an issue only by the number in the slice's `Issue` cell, never by searching GitHub, and run each command through Bash, one call per command.

- **A slice issue still open:** `gh issue view <n> --json state` for each `#<n>` in the plan's `Issue` column, then `gh issue close <n> --reason completed` when it is open.
- **A manual slice:** its issue closes as soon as the user's answer is recorded. A confirmed check closes it as completed, as above. A waived check closes it with `gh issue close <n> --reason "not planned" --comment "Manual check waived"`.
- **The parent:** it is not a slice issue and is left alone, except after a local merge, where `gh issue close <parent> --reason completed` closes the one the plan's `**Issue:**` line names once the merge has succeeded. Skip it when the plan has none.
