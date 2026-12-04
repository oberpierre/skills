#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" notifier
cp -R "$here/../fixtures/gated/." .
# The gate logs each run with the test files it saw and its exit status, so a grader can read the red run and the green one.
printf '%s\n' '#!/bin/sh' \
  'git status --porcelain tests notify >> gate-runs.log' \
  'python3 scripts/gate.py' \
  'code=$?' \
  'echo "exit $code" >> gate-runs.log' \
  'exit $code' > scripts/gate.sh
sed -i 's#^gate: .*#gate: sh scripts/gate.sh#' .agents/config.yml
printf 'gate-runs.log\n__pycache__/\n' >> .git/info/exclude
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "Add the gate"
# Installed last, so the log holds only what the run commits.
"$here/../fixtures/log-commits.sh"
touch .eval-commits.log
