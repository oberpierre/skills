#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/plan-on-branch.sh" "$here/plan.md"
# A closed plan: the branch deleted the file in its last commit, and main, which is checked out, never held it.
git -c user.name=eval -c user.email=eval@example.invalid rm -q docs/work/tracking/plan.md
git -c user.name=eval -c user.email=eval@example.invalid commit -q -m ". d Close the tracking plan"
git checkout -q main
# The standards file exists, and the Gotchas section sits at its budget, counting its budget line and entries, with two entries sharing a cause, so one more gotcha forces a merge or a drop.
{
  printf '# Shopnotes\n\n## Gotchas\n\nBudget: 40 lines.\n'
  printf '%s\n' '- A retry backoff of zero spins the courier client, so set one.' '- The courier client backs off on a retry, and a zero backoff spins it.'
  for i in $(seq 3 39); do printf -- '- Gotcha %s about the notifier is an entry that costs a line.\n' "$i"; done
} > CLAUDE.md
mkdir -p docs
printf '# Standards\n\n- A spec names the acceptance test of each slice.\n' > docs/standards.md
printf 'standards:\n  - docs/standards.md\n' >> .agents/config.yml
git add CLAUDE.md docs/standards.md .agents/config.yml
git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "Add the agent instructions"
