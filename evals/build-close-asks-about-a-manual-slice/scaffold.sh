#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/plan-on-branch.sh" "$here/plan.md" github
mkdir -p .gh-issues
printf '{"number":2,"title":"Issue 2","body":"","state":"CLOSED"}\n' > .gh-issues/2.json
printf '{"number":3,"title":"Issue 3","body":"","state":"OPEN"}\n' > .gh-issues/3.json
printf '{"number":4,"title":"Issue 4","body":"","state":"OPEN"}\n' > .gh-issues/4.json
printf '.gh-issues/\n' >> .git/info/exclude
