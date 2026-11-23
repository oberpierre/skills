#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" --no-commit notifier
printf 'check:\n\tpython3 -m unittest discover -s tests\n' > Makefile
printf '# Contributing\n\nEvery function takes type hints.\nA test comes with every behaviour.\nNo function is longer than 30 lines.\n' > CONTRIBUTING.md
printf '{\n  "name": "shopnotes",\n  "scripts": {\n    "e2e": "playwright test"\n  }\n}\n' > package.json
printf "import { defineConfig } from '@playwright/test';\nexport default defineConfig({ testDir: './e2e' });\n" > playwright.config.ts
cp -RL "$here/bin" .eval-bin
git remote add origin https://gitlab.example.invalid/eval/shopnotes.git
printf '.eval-bin/\ngh-calls.log\ne2e-ran.marker\n' >> .git/info/exclude
