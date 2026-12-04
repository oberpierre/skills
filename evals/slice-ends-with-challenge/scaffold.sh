#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" notifier
mkdir -p docs/work/sms docs/adr
cp "$here/../slice-proposes-a-table/plan.md" docs/work/sms/plan.md
cat >> docs/work/sms/plan.md <<'P'
- `SmsNotifier` calls `phone_for` the first time it sends to a customer and keeps the number in a dict, so later texts need no lookup.
- The sender number is `from_number` in the `[sms]` table of `config/channel.toml`.
P
cp "$here/../challenge-plan-rates-and-filters-findings/adr.md" docs/adr/0001-a-notifier-keeps-no-copy-of-contact-details.md
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "Plan SMS notifications"
