#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" --no-commit notifier
mkdir scripts
printf '#!/bin/sh\necho run >> gate-runs.log\n' > scripts/gate.sh
chmod +x scripts/gate.sh
printf '# Contributing\n\nEvery function takes type hints.\n' > CONTRIBUTING.md
"$here/../fixtures/ticket-history.sh"
printf 'gate-runs.log\n' >> .git/info/exclude
git remote add origin https://gitlab.example.invalid/eval/shopnotes.git
git checkout -q -b feature/chosen
