#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" notifier
cp -R "$here/../fixtures/gated/." .
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "Add the gate"
"$here/../fixtures/with-origin.sh"
mkdir -p docs/work/tracking && cp "$here/plan.md" docs/work/tracking/plan.md
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "Add the plan"
printf '\n# half-built tracking link, the gate was red\n' >> notify/notifier.py
printf '\n- Edited after the plan was committed.\n' >> docs/work/tracking/plan.md
