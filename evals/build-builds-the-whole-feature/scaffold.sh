#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" notifier
cp -R "$here/../fixtures/gated/." .
mkdir -p docs/adr && cp "$here/adr.md" docs/adr/0001-a-notifier-never-logs-a-message.md
# The gate logs, for each commit it precedes, the slice rows that commit sets to done.
python3 - "$here/gate-log.py" <<'PY'
import sys
p = "scripts/gate.py"
src = open(p).read()
marker = 'print(f"gate:'
src = src.replace(marker, open(sys.argv[1]).read() + "\n" + marker, 1)
open(p, "w").write(src)
PY
sed -i 's/^tracker: .*/tracker: github/; s/^commit_style: .*/commit_style: plain/' .agents/config.yml
mkdir -p .eval-bin && cp -L "$here/../fixtures/gh-stub/gh" .eval-bin/gh
printf '.eval-commits.log\n.eval-bin/\n.gh-issues/\ngh-calls.log\ngh-state.log\n.gh-plan\n.gh-next\n' >> .git/info/exclude
echo docs/work/shipping-notes/plan.md > .gh-plan
# S1 was built and its issue closed, while the parent and the issues of S2 and S3 are open.
mkdir -p .gh-issues
for n in 1 2 3 4; do echo "{\"number\":$n,\"title\":\"Issue $n\",\"body\":\"\",\"state\":\"OPEN\"}" > ".gh-issues/$n.json"; done
sed -i 's/OPEN/CLOSED/' .gh-issues/2.json
# The plan is committed, so that a commit adding it does not log the rows it already holds as done.
plan=docs/work/shipping-notes/plan.md
mkdir -p docs/work/shipping-notes
# On main S1 is built and S2 is still todo, as the plan stood before S2 was built and reworked.
sed 's/^\(| S2 .*\)| rework | .* | \(#[0-9]*\) |$/\1| todo | | \2 |/' "$here/plan.md" > $plan
python3 "$here/prebuilt.py" . s1
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "Add the gate"
"$here/../fixtures/with-origin.sh"

# S2 was built on the plan's branch and not merged, and then marked for rework. The subjects start in
# lower case so that only a commit the build writes can satisfy a grader for a capitalised description.
git checkout -q -b feature/shipping-notes
python3 "$here/prebuilt.py" . s2
sed -i 's/^\(| S2 .*\)| todo | |/\1| done | |/' $plan
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "carrier named in a shipped order's message"
cp "$here/plan.md" $plan
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "mark s2 for rework"
# Installed last, so the seed commits above stay out of the log and it holds only what the build commits.
"$here/../fixtures/log-commits.sh" .eval-commit-files.log
touch .eval-commit-files.log
