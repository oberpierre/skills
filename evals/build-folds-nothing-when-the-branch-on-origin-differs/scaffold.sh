#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/plan-on-branch.sh" "$here/plan.md" github
# The branch is already on origin as the user's backup, with the same files the fold leaves.
"$here/../fixtures/folded-history.sh" "$here/plan.md" push-log on-origin
mkdir -p .gh-issues
printf '{"number":2,"title":"Issue 2","body":"","state":"OPEN"}\n' > .gh-issues/2.json
printf '{"number":3,"title":"Issue 3","body":"","state":"CLOSED"}\n' > .gh-issues/3.json
printf '.gh-issues/\n' >> .git/info/exclude
# The local branch holds a README change origin lacks, so the trees differ and nothing is folded.
echo "Order messages link their tracking page." >> README.md
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "^ D Note the tracking link in the README"
touch .eval-rebase.log
