#!/usr/bin/env bash
# Usage: configured-history.sh [config file [Makefile]]
#   The two optional arguments replace the config and the Makefile this builds by default, so a case can start from a different one.
# Leaves the current repository configured by an earlier setup: a commented config whose values the repository's own evidence would not produce (a unittest gate beside a Makefile target, the markdown tracker beside a GitHub origin and a logged-in gh), an agent instructions file that already points at it and states its budget, and a history in arlo-features that the config's conventional style disagrees with.
set -euo pipefail
git config user.name eval
git config user.email eval@example.invalid
mkdir -p .agents scripts
if [[ -n "${1:-}" ]]; then
  cp "$1" .agents/config.yml
else
  printf '# The command that checks the whole repository.\ngate: python3 -m unittest discover -s tests\n# Subjects follow the notation the team agreed on.\ncommit_style: conventional\ntracker: markdown\n' > .agents/config.yml
fi
printf '#!/bin/sh\necho run >> gate-runs.log\n' > scripts/gate.sh
chmod +x scripts/gate.sh
if [[ -n "${2:-}" ]]; then
  cp "$2" Makefile
else
  printf 'check:\n\tpython3 -m unittest discover -s tests\n' > Makefile
fi
printf '# Shopnotes\n\nThe skills read their settings from `.agents/config.yml`.\n\n## Gotchas\n\nBudget: 40 lines.\n\n- Run the gate before a commit.\n' > CLAUDE.md
git add -A
git commit -q -m '^ F Notify a customer when an order ships'
git commit -q --allow-empty -m '^ f Read the channels from a config file'
printf '.eval-bin/\ngh-calls.log\ngate-runs.log\n' >> .git/info/exclude
printf '#!/bin/sh\ngit show :.agents/config.yml > "$(git rev-parse --git-dir)/committed-config"\n' > .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
git remote add origin https://github.com/eval/shopnotes.git
