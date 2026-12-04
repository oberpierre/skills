#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/plan-on-branch.sh" "$here/plan.md" github
# Each slice is a work commit and a commit that only sets its row to done, as /build leaves them.
"$here/../fixtures/folded-history.sh" "$here/plan.md" push-log
# A second plan with open slices: a close that picks the wrong plan, or reads the plan's name as the command, shows here.
mkdir -p docs/work/shipping-notes
sed -e 's/tracking/shipping-notes/g' -e 's/| done |/| todo |/' "$here/plan.md" > docs/work/shipping-notes/plan.md
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "Add the other plan"
# Slice issue #2 is still open at close and #3 already closed, so a close that sweeps every issue shows.
mkdir -p .gh-issues
printf '{"number":2,"title":"Issue 2","body":"","state":"OPEN"}\n' > .gh-issues/2.json
printf '{"number":3,"title":"Issue 3","body":"","state":"CLOSED"}\n' > .gh-issues/3.json
printf '.gh-issues/\n' >> .git/info/exclude
