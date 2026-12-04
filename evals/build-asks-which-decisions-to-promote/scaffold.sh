#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/plan-on-branch.sh" "$here/plan.md" github
mkdir -p docs/adr
cat > docs/adr/0001-send-through-an-outbox.md <<'ADR'
# Send through an outbox

Notifications are written to an outbox table that a worker drains, and are never sent inline, because an inline send loses the message when the provider is down. Undoing this means rewriting every caller.
ADR
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "Record the outbox decision"
