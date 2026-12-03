#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" --no-commit notifier
"$here/../fixtures/configured-history.sh" "$here/../fixtures/configs/failing-value.yml"
cp -RL "$here/bin" .eval-bin
