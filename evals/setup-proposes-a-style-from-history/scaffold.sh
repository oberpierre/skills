#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" --no-commit notifier
printf 'check:\n\tpython3 -m unittest discover -s tests\n' > Makefile
"$here/../fixtures/ticket-history.sh"
cp -RL "$here/bin" .eval-bin
git remote add origin https://gitlab.example.invalid/eval/shopnotes.git
printf '.eval-bin/\ngh-calls.log\n' >> .git/info/exclude
