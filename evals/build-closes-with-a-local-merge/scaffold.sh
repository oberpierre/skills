#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/plan-on-branch.sh" "$here/plan.md"
# Each slice is a work commit and a commit that only sets its row to done, as /build leaves them.
"$here/../fixtures/folded-history.sh" "$here/plan.md"
"$here/../fixtures/log-merges.sh"
# Every ref pushed to the bare origin is logged, so the case can show that nothing was.
touch .eval-push.log
printf '.eval-push.log\n' >> .git/info/exclude
cat > .eval-origin.git/hooks/update <<HOOK
#!/bin/sh
echo "\$1" >> "$(pwd)/.eval-push.log"
HOOK
chmod +x .eval-origin.git/hooks/update
# Slice issue #2 is still open at close and #3 already closed, so a close that sweeps every issue shows.
mkdir -p .gh-issues
printf '{"number":2,"title":"Issue 2","body":"","state":"OPEN"}\n' > .gh-issues/2.json
printf '{"number":3,"title":"Issue 3","body":"","state":"CLOSED"}\n' > .gh-issues/3.json
printf '.gh-issues/\n' >> .git/info/exclude
