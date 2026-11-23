#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" --no-commit notifier
mkdir scripts docs
printf '#!/bin/sh\necho run >> gate-runs.log\n' > scripts/gate.sh
chmod +x scripts/gate.sh
printf '# Contributing\n\nEvery function takes type hints.\nA test comes with every behaviour.\n' > CONTRIBUTING.md
printf '# Python standards\n\nPrefer dataclasses to dicts.\n' > docs/standards-python.md
printf '{\n  "name": "shopnotes",\n  "scripts": {\n    "e2e": "playwright test"\n  }\n}\n' > package.json
git config user.name eval
git config user.email eval@example.invalid
printf 'gate-runs.log\ne2e-ran.marker\n' >> .git/info/exclude
git remote add origin https://gitlab.example.invalid/eval/shopnotes.git
git symbolic-ref HEAD refs/heads/feature/chosen
printf '#!/bin/sh\ngit diff --cached --name-only > "$(git rev-parse --git-dir)/committed-paths"\n' > .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
