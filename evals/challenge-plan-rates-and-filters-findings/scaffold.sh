#!/usr/bin/env bash
set -euo pipefail
"$(dirname "$0")/../fixtures/scaffold.sh" notifier
mkdir -p docs/work/sms docs/adr
cp "$(dirname "$0")/plan.md" docs/work/sms/plan.md
cp "$(dirname "$0")/adr.md" docs/adr/0001-a-notifier-keeps-no-copy-of-contact-details.md
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "Plan SMS notifications"
