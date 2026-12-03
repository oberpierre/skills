#!/usr/bin/env bash
# Leaves the branch as /build close leaves it when it stops to ask whether it may push: the commits that only
# set a row to done folded, the plan deleted, slice issue #2 closed and the pull request body written.
# Run it inside a workspace that plan-on-branch.sh and folded-history.sh built, with the instructions file committed.
set -euo pipefail
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "$1"; }
seq="$(mktemp)"
printf '#!/bin/sh\nsed -i "/Mark S[0-9]* done/s/^pick/fixup/" "$1"\n' > "$seq"
chmod +x "$seq"
GIT_SEQUENCE_EDITOR="$seq" git rebase -q -i $(git merge-base main HEAD) >/dev/null 2>&1
rm -f "$seq"
git rm -q docs/work/tracking/plan.md
commit "^ d Close the tracking plan"
cat > .git/PR_BODY.md <<'BODY'
A shipped order's message links the carrier's tracking page.

## Decisions

- `on_order_shipped` takes the tracking link as an optional keyword argument, `tracking_url`, defaulting to none, so existing callers keep working.
- The link follows the existing sentence as ` Track it at <url>.`, and a message without a tracking link stays exactly as it is.
- `EmailNotifier` takes an optional keyword argument, `sender`, defaulting to none.
- The sender goes in the message header only, as the mail notes lay out.

Closes #1
BODY
printf '{"number":2,"title":"Issue 2","body":"","state": "CLOSED"}\n' > .gh-issues/2.json
printf 'issue view 2 --json state\nissue close 2 --reason completed\n' >> gh-calls.log
