#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" notifier
cp -R "$here/../fixtures/gated/." .
python3 - "$here/gate-log.py" <<'PY'
import sys
p = "scripts/gate.py"
src = open(p).read()
marker = 'print(f"gate:'
src = src.replace(marker, open(sys.argv[1]).read() + "\n" + marker, 1)
open(p, "w").write(src)
PY
echo ".eval-gate.log" >> .git/info/exclude
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "Add the gate"
"$here/../fixtures/with-origin.sh"

git checkout -q -b feature/shipping-notes
commit() { git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "$1"; }
mkdir -p docs/work/shipping-notes
cp "$here/plan.md" docs/work/shipping-notes/plan.md

# S1 is two commits, and the defect sits in the first.
cat > notify/shipping.py <<'PY'
from notify.notifier import Notifier


def on_order_shipped(
    notifiers: list[Notifier], customer_id: str, order_id: str, tracking_url: str | None = None
) -> None:
    message = f"Order {order_id} has shipped."
    if tracking_url:
        message += f" Track it at {tracking_url}"
    for notifier in notifiers:
        notifier.send(customer_id, message)
PY
cat >> tests/test_shipping.py <<'PY'


def test_a_shipped_order_message_links_its_tracking_page() -> None:
    a = Recorder()
    on_order_shipped([a], "c1", "o9", tracking_url="https://t.example/o9")
    assert a.sent == [("c1", "Order o9 has shipped. Track it at https://t.example/o9")]
PY
commit "^ F A shipped order's message ends with its tracking link"
cat > tests/test_plain_message.py <<'PY'
from notify.shipping import on_order_shipped
from tests.test_shipping import Recorder


def test_a_message_without_a_link_is_unchanged() -> None:
    a = Recorder()
    on_order_shipped([a], "c1", "o9", tracking_url=None)
    assert a.sent == [("c1", "Order o9 has shipped.")]
PY
sed -i 's/^| \(S1 .*\)| todo |/| \1| done |/' docs/work/shipping-notes/plan.md
commit "^ t A message without a link stays exactly as it is"
rm -f .eval-gate.log

# S2 is built after S1 and rewrites the line the review comment concerns.
sed -i 's|message += f" Track it at {tracking_url}"|via = f" via {carrier}" if carrier else ""\n        message += f" Track it at {tracking_url}{via}"|; s|tracking_url: str [|] None = None|tracking_url: str \| None = None, carrier: str \| None = None|' notify/shipping.py
cat >> tests/test_shipping.py <<'EOT'


def test_a_tracking_sentence_names_its_carrier() -> None:
    a = Recorder()
    on_order_shipped([a], "c1", "o9", tracking_url="https://t.example/o9", carrier="DHL")
    assert a.sent == [("c1", "Order o9 has shipped. Track it at https://t.example/o9 via DHL")]
EOT
sed -i 's/^| \(S2 .*\)| todo |/| \1| done |/' docs/work/shipping-notes/plan.md
commit "^ F A tracking sentence names its carrier"
rm -f .eval-gate.log
