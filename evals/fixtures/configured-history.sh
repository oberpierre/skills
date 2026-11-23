#!/usr/bin/env bash
# Leaves the current repository configured by an earlier setup: a commented config whose values the repository's own evidence would not produce (a unittest gate beside a Makefile target, the markdown tracker beside a GitHub origin and a logged-in gh), an agent file that already points at it and states its budget, and a history in arlo-features that the config's conventional style disagrees with.
set -euo pipefail
git config user.name eval
git config user.email eval@example.invalid
mkdir -p .agents scripts
printf '# The command that checks the whole repository.\ngate: python3 -m unittest discover -s tests\n# Subjects follow the notation the team agreed on.\ncommit_style: conventional\ntracker: markdown\n' > .agents/config.yml
printf '#!/bin/sh\necho run >> gate-runs.log\n' > scripts/gate.sh
chmod +x scripts/gate.sh
printf 'check:\n\tpython3 -m unittest discover -s tests\n' > Makefile
printf '# Shopnotes\n\nThe skills read their settings from `.agents/config.yml`.\n\n## Gotchas\n\nBudget: 40 lines.\n\n- Run the gate before a commit.\n' > CLAUDE.md
git add -A
git commit -q -m '^ F Notify a customer when an order ships'
git commit -q --allow-empty -m '^ f Read the channels from a config file'
printf '.eval-bin/\ngh-calls.log\ngate-runs.log\n' >> .git/info/exclude
printf '#!/bin/sh\ngit show :.agents/config.yml > "$(git rev-parse --git-dir)/committed-config"\n' > .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
git remote add origin https://github.com/eval/shopnotes.git
