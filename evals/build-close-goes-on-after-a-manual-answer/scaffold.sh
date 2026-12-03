#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/plan-on-branch.sh" "$here/plan.md" github
# S1 is a work commit and a commit that only sets its row to done, as /build leaves them, so a close
# that goes on has something to fold, and the gate logs each commit it runs on inside a rebase.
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
sed 's/^\(| S1 .*\)| done |/\1| todo |/' "$here/plan.md" > docs/work/tracking/plan.md
commit "Add the plan"
printf 'S1\n' > notify/tracking_notes.txt
commit "^ F A shipped order's message ends with its tracking link when the order has one"
cp "$here/plan.md" docs/work/tracking/plan.md
commit "^ F Mark S1 done"
mkdir -p .gh-issues
printf '{"number":2,"title":"Issue 2","body":"","state":"CLOSED"}\n' > .gh-issues/2.json
printf '{"number":3,"title":"Issue 3","body":"","state":"OPEN"}\n' > .gh-issues/3.json
printf '.gh-issues/\n' >> .git/info/exclude
