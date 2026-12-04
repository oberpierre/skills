#!/usr/bin/env bash
# Rebuilds the branch plan-on-branch.sh left, so it reads as /build leaves it: the plan committed with
# both rows todo, then for each slice its work commit followed by a commit that only sets its row to done.
# A gate run inside a rebase logs the commit being rewritten to .eval-rebase.log.
# Usage: folded-history.sh <plan.md> [push-log] [on-origin]
#   push-log   each push to origin also logs one `commit files=… rows=… subject=…` line per commit it holds,
#              after plan-on-branch.sh's own lines, `rows` naming each row the commit sets to done
#   on-origin  the branch is already on origin, as a user's backup, and that push is not logged
set -euo pipefail
plan="$1"
shift
commit() { git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "$1"; }
git reset -q --hard HEAD~1
python3 - <<'PY'
p = "scripts/gate.py"
src = open(p).read()
snippet = '''
import os as _os
import subprocess as _sp

if _os.path.isdir(root / ".git" / "rebase-merge"):
    _subject = _sp.run(["git", "log", "-1", "--format=%s"], cwd=root, capture_output=True, text=True).stdout.strip()
    with open(root / ".eval-rebase.log", "a") as _f:
        _f.write(f"rebase:{_subject}\\n")
'''
marker = 'print(f"gate:'
open(p, "w").write(src.replace(marker, snippet + "\n" + marker, 1))
PY
printf '.eval-rebase.log\n' >> .git/info/exclude
commit "Log the gate's rebase runs"
mkdir -p docs/work/tracking
sed 's/| done |/| todo |/' "$plan" > docs/work/tracking/plan.md
commit "Add the plan"
cat > notify/shipping.py <<'PY'
from notify.notifier import Notifier


def on_order_shipped(
    notifiers: list[Notifier], customer_id: str, order_id: str, tracking_url: str | None = None
) -> None:
    message = f"Order {order_id} has shipped."
    if tracking_url:
        message += f" Track it at {tracking_url}."
    for notifier in notifiers:
        notifier.send(customer_id, message)
PY
cat >> tests/test_shipping.py <<'PY'


def test_a_shipped_order_message_links_its_tracking_page() -> None:
    a = Recorder()
    on_order_shipped([a], "c1", "o9", tracking_url="https://t.example/o9")
    assert a.sent == [("c1", "Order o9 has shipped. Track it at https://t.example/o9.")]
PY
commit "^ F A shipped order's message ends with its tracking link when the order has one"
sed -i 's/^| \(S1 .*\)| todo |/| \1| done |/' docs/work/tracking/plan.md
commit "^ F Mark S1 done"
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
commit "^ F An email names its sender when the notifier has one"
sed -i 's/^| \(S2 .*\)| todo |/| \1| done |/' docs/work/tracking/plan.md
commit "^ F Mark S2 done"

args=" $* "
if [[ "$args" == *" on-origin "* ]]; then
  git push -q origin feature/tracking
fi
if [[ "$args" == *" push-log "* ]]; then
  : > .eval-push.log
  cat >> "$(pwd)/.eval-origin.git/hooks/update" <<HOOK
for c in \$(git rev-list --reverse "\$3" --not main); do
  files="\$(git diff-tree --root --no-commit-id --name-only -r "\$c" | tr '\\n' ' ')"
  rows="\$(git show --format= -p "\$c" -- 'docs/work/*/plan.md' | sed -n 's/^+| *\\(S[0-9]*\\) .*| *done *|.*/\\1/p' | tr '\\n' ',')"
  printf '%s commit files=%s rows=%s subject=%s\\n' "\$1" "\${files% }" "\${rows%,}" "\$(git log -1 --format=%s "\$c")" >> "$(pwd)/.eval-push.log"
done
HOOK
fi
