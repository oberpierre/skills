#!/usr/bin/env bash
# Fails a case whose `# also-covers:` header is not on line 3 or names a skill
# with no folder, so `evals/run.sh --changed` never meets a malformed value.
# Usage: evals/check-also-covers.sh [repository root]
set -euo pipefail

root="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
status=0
fail() {
  echo "check-also-covers: $1" >&2
  status=1
}

shopt -s nullglob
for case_yaml in "$root"/evals/*/case.yaml; do
  rel="evals/$(basename "$(dirname "$case_yaml")")/case.yaml"
  matches="$(grep -n '^# also-covers:' "$case_yaml" | cut -d: -f1 || true)"
  [[ -n "$matches" ]] || continue
  if [[ "$matches" != 3 ]]; then
    fail "$rel has '# also-covers:' somewhere other than line 3"
    continue
  fi
  value="$(sed -n '3s/^# also-covers://p' "$case_yaml")"
  if [[ -z "${value//[[:space:]]/}" ]]; then
    fail "$rel names no skill on its '# also-covers:' line"
    continue
  fi
  # run.sh deletes spaces and splits on commas, so any other separator would fuse two names.
  if [[ ! "$value" =~ ^\ *[A-Za-z0-9_-]+(\ *,\ *[A-Za-z0-9_-]+)*\ *$ ]]; then
    fail "$rel does not hold comma-separated skill names on its '# also-covers:' line"
    continue
  fi
  IFS=, read -r -a skills <<< "${value// /}"
  for skill in "${skills[@]}"; do
    [[ -d "$root/skills/$skill" ]] || fail "$rel names '$skill', which has no skills/$skill folder"
  done
done
exit "$status"
