#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" notifier
mkdir -p .eval-bin .gh-pr
cp -L "$here/../fixtures/gh-stub/gh" .eval-bin/gh
printf '.eval-bin/\n.gh-pr/\ngh-calls.log\n' >> .git/info/exclude
# No commit ever held the plan, as after a squash merge and a deleted branch, so only the pull request carries its notes.
# The decoy comes first, because a search by a path prefix returns it ahead of the target.
python3 -I - <<'PY'
import json
decoy = "A courier refund flow.\n\n## Decisions\n\n- Refunds go through the courier.\n\n## Retro notes\n\n- S1 left out the refund window, which support asked for.\n\nPlan: docs/work/tracking-v2/plan.md\n\nCloses #20\n"
target = "A shipped order's message links the carrier's tracking page.\n\n## Decisions\n\n- `on_order_shipped` takes `tracking_url` as an optional keyword argument.\n\n## Retro notes\n\n- S1 left out the parcel weight, which a reviewer asked for after the first look.\n- S2 assumed a sender, and the courier code made it optional.\n\nPlan: docs/work/tracking/plan.md\n\nCloses #1\n"
json.dump([{"number": 31, "body": decoy}, {"number": 7, "body": target}], open(".gh-pr/list.json", "w"))
PY
