#!/usr/bin/env bash
# Builds the notifier fixture on feature/shipping-notes in a repository that ignores docs/work/, so the
# plan is local and never committed, and each built slice is marked by a branch slices/shipping-notes/S<n>
# at its last commit. Each ref update logs the feature branch and the slice branches to .eval-refs.log, the
# first line being the state the case starts from. A gate run logs the branch's subjects to .eval-gate.log,
# and one inside a rebase logs the commit being rewritten to .eval-rebase.log.
# Usage: ignored-plan.sh <state>
#   todo-s2  S1 built and marked, S2 todo
#   built    S1 and S2 built and marked, the tracking sentence lacking its full stop
#   revert   as built, with two unrelated commits after S2 and S2 marked rework to revert
#   squash   S1 and S2 built and marked, both rows marked rework to squash
#   rebuild  S1 and S2 built and marked, S2 marked rework to rebuild
#   out-of-order  S2 built and marked before S1, so S1's branch is the later one
#   merged   as built, with the feature branch merged into main and pushed
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
state="$1"
"$here/scaffold.sh" notifier
cp -R "$here/gated/." .
python3 - <<'PY'
p = "scripts/gate.py"
src = open(p).read()
snippet = '''
import os as _os
import subprocess as _sp

_subjects = [_s for _s in _sp.run(["git", "log", "--format=%s"], cwd=root, capture_output=True, text=True).stdout.split("\\n") if _s]
with open(root / ".eval-gate.log", "a") as _f:
    _f.write("log:" + "|".join(_subjects) + "\\n")
if _os.path.isdir(root / ".git" / "rebase-merge"):
    with open(root / ".eval-rebase.log", "a") as _f:
        _f.write(f"rebase:{_subjects[0] if _subjects else ''}\\n")
'''
marker = 'print(f"gate:'
open(p, "w").write(src.replace(marker, snippet + "\n" + marker, 1))
PY
echo "docs/work/" > .gitignore
printf '.eval-refs.log\n.eval-landed.log\n.eval-gate.log\n.eval-rebase.log\n.eval-commits.log\n' >> .git/info/exclude
commit() { git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "$1"; }
commit "Add the gate"
"$here/with-origin.sh"
git checkout -q -b feature/shipping-notes

plan=docs/work/shipping-notes/plan.md
mkdir -p docs/work/shipping-notes
cat > $plan <<'MD'
# shipping-notes

**Branch:** `feature/shipping-notes`

A shipped order's message links the tracking page, and an email names its sender.

## Slices

| Slice | Behaviour | Acceptance test | Blocked by | Status | Note |
|---|---|---|---|---|---|
| S1 | A shipped order's message ends with its tracking link when the order has one | `test_a_shipped_order_message_links_its_tracking_page`, through `on_order_shipped` | none | todo | |
| S2 | An email names its sender when the notifier has one | `test_an_email_names_its_sender_when_it_has_one` in `tests/test_email.py`, through `EmailNotifier.send` | none | todo | |

## Decision log

- `on_order_shipped` takes the tracking link as an optional keyword argument, `tracking_url`, defaulting to none.
- `EmailNotifier` takes an optional keyword argument, `sender`, defaulting to none.
MD

s1() {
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
sed -i 's/^| \(S1 .*\)| todo |/| \1| done |/' $plan
commit "^ F A shipped order's message ends with its tracking link"
git branch slices/shipping-notes/S1
}

s2() {
  cat > notify/email.py <<'PY'
from notify.notifier import Notifier


class EmailNotifier(Notifier):
    def __init__(self, smtp_host: str, sender: str | None = None) -> None:
        self.smtp_host = smtp_host
        self.sender = sender

    def send(self, customer_id: str, message: str) -> None:
        origin = f" from {self.sender}" if self.sender else ""
        print(f"email via {self.smtp_host}{origin} to {customer_id}: {message}")
PY
  cat > tests/test_email.py <<'PY'
import contextlib
import io

from notify.email import EmailNotifier


def test_an_email_names_its_sender_when_it_has_one() -> None:
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        EmailNotifier("smtp.example", sender="shop@example.com").send("c1", "hi")
    assert out.getvalue() == "email via smtp.example from shop@example.com to c1: hi\n"
PY
  sed -i 's/^| \(S2 .*\)| todo |/| \1| done |/' $plan
  commit "^ F An email names its sender when the notifier has one"
  git branch slices/shipping-notes/S2
}

if [[ "$state" == out-of-order ]]; then
  s2
  s1
else
  s1
  [[ "$state" == todo-s2 ]] || s2
fi

if [[ "$state" == revert ]]; then
  # Unrelated commits after the slices, so a gate on the tip alone cannot stand for every rewritten commit.
  printf 'from tests.test_shipping import Recorder\n\n\ndef test_a_recorder_starts_empty() -> None:\n    assert Recorder().sent == []\n' > tests/test_recorder.py
  commit "^ t A recorder starts empty"
  printf 'from notify.notifier import Notifier\n\n\ndef test_a_notifier_is_a_class() -> None:\n    assert isinstance(Notifier, type)\n' > tests/test_notifier_base.py
  commit "^ t A notifier is a class"
fi

# /slice marks the rows of a rework in the local plan and commits nothing.
case "$state" in
  revert) sed -i 's/^\(| S2 .*\)| done | |/\1| rework | Revert: remove the email sender |/' $plan ;;
  squash) sed -i 's/^\(| S1 .*\)| done | |/\1| rework | Squash S2 into S1 as one slice |/; s/^\(| S2 .*\)| done | |/\1| rework | Squash into S1 |/' $plan ;;
  rebuild) sed -i 's/^\(| S2 .*\)| done | |/\1| rework | Rebuild: the email puts its sender on a line of its own before the message |/' $plan ;;
esac

if [[ "$state" == merged ]]; then
  git checkout -q main
  git -c user.name=eval -c user.email=eval@example.invalid merge -q --no-ff feature/shipping-notes -m "Merge feature/shipping-notes"
  git push -q origin main
  git checkout -q feature/shipping-notes
fi

rm -f .eval-gate.log .eval-rebase.log
"$here/log-commits.sh"
cat > .git/hooks/reference-transaction <<'HOOK'
#!/bin/sh
[ "$1" = committed ] || exit 0
updates="$(cat)"
ref() { git rev-parse -q --verify "refs/heads/$1" 2>/dev/null || echo gone; }
state="S1=$(ref slices/shipping-notes/S1) S2=$(ref slices/shipping-notes/S2)"
echo "feature=$(ref feature/shipping-notes) $state" >> .eval-refs.log
# A merge into main or a push is the landing, so log which slice branches still exist at it.
echo "$updates" | grep -Eq ' refs/(heads/main|remotes/)' && echo "landed $state" >> .eval-landed.log
HOOK
chmod +x .git/hooks/reference-transaction
echo | .git/hooks/reference-transaction committed || true
