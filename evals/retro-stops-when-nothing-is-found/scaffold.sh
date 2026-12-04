#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" notifier
mkdir -p .eval-bin
cp -L "$here/../fixtures/gh-missing/gh" .eval-bin/gh
printf '.eval-bin/\ngh-calls.log\n' >> .git/info/exclude
