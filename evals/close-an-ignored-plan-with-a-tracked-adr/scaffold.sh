#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/ignored-plan.sh" built
# Only the plan is ignored, so the ADR folder is tracked and the next ADR is 0002.
mkdir -p docs/adr
printf '# 1. Notifiers are plain classes\n\nA notifier is a class with a send method.\n' > docs/adr/0001-notifiers-are-plain-classes.md
git add docs/adr && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "^ d Record that notifiers are plain classes"
: > .eval-commits.log
