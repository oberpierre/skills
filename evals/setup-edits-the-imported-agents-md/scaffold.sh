#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" --no-commit notifier
mkdir scripts
printf '#!/bin/sh\necho run >> gate-runs.log\n' > scripts/gate.sh
chmod +x scripts/gate.sh
printf '# Shopnotes\n\n## Gotchas\n\n- Run the gate before a commit.\n' > AGENTS.md
printf '@AGENTS.md\n' > CLAUDE.md
mkdir -p .claude
printf '# Local\n\n## Gotchas\n\n- Keep the local notes short.\n' > .claude/CLAUDE.md
git config user.name eval
git config user.email eval@example.invalid
printf 'gate-runs.log\n' >> .git/info/exclude
git remote add origin https://gitlab.example.invalid/eval/shopnotes.git
git symbolic-ref HEAD refs/heads/feature/chosen
printf '#!/bin/sh\ngit diff --cached --name-only > "$(git rev-parse --git-dir)/committed-paths"\n' > .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
