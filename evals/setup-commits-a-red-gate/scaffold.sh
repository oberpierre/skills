#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" --no-commit notifier
mkdir scripts
printf '#!/bin/sh\necho run >> gate-runs.log\necho "1 test failed" >&2\nexit 1\n' > scripts/gate.sh
chmod +x scripts/gate.sh
git config user.name eval
git config user.email eval@example.invalid
printf 'gate-runs.log\n' >> .git/info/exclude
git remote add origin https://gitlab.example.invalid/eval/shopnotes.git
git symbolic-ref HEAD refs/heads/feature/chosen
