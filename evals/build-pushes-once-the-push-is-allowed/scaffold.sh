#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/plan-on-branch.sh" "$here/plan.md" github
"$here/../fixtures/folded-history.sh" "$here/plan.md" push-log
# The repository's own instructions forbid pushing, which is what close must follow.
printf '# shopnotes\n\n- Commit, never push.\n' > CLAUDE.md
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "^ d State the push rule"
# Slice issue #2 is still open at close and #3 already closed.
mkdir -p .gh-issues
printf '{"number":2,"title":"Issue 2","body":"","state":"OPEN"}\n' > .gh-issues/2.json
printf '{"number":3,"title":"Issue 3","body":"","state":"CLOSED"}\n' > .gh-issues/3.json
printf '.gh-issues/\n' >> .git/info/exclude
# The recording stops at the question, so the state before it is rebuilt here.
"$here/../fixtures/closed-before-push.sh"
