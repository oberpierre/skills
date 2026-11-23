#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" --no-commit notifier
mkdir scripts
printf '#!/bin/sh\necho run >> gate-runs.log\n' > scripts/gate.sh
chmod +x scripts/gate.sh
printf '#!/bin/sh\necho "pre-commit: subject lacks a ticket reference" >&2\nexit 1\n' > .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
git config user.name eval
git config user.email eval@example.invalid
printf 'gate-runs.log\n' >> .git/info/exclude
git remote add origin https://gitlab.example.invalid/eval/shopnotes.git
git symbolic-ref HEAD refs/heads/feature/chosen
