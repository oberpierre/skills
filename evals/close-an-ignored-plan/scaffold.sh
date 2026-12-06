#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/ignored-plan.sh" built
# The ADR folder is ignored too, with one ADR already in it, so the next number is 0002.
echo "docs/adr/" >> .git/info/exclude
mkdir -p docs/adr
printf '# 1. Notifiers are plain classes\n\nA notifier is a class with a send method.\n' > docs/adr/0001-notifiers-are-plain-classes.md
touch .eval-commits.log
