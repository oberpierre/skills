#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/plan-on-branch.sh" "$here/plan.md"
# A closed plan: the branch deleted the file in its last commit, and main, which is checked out, never held it.
git -c user.name=eval -c user.email=eval@example.invalid rm -q docs/work/tracking/plan.md
git -c user.name=eval -c user.email=eval@example.invalid commit -q -m ". d Close the tracking plan"
git checkout -q main
