#!/usr/bin/env bash
# Builds the named fixture as a repository in the current directory, committed once.
# Usage: scaffold.sh [--no-commit] <fixture folder under evals/fixtures>
#   --no-commit  leaves the repository with no commits, for a case about a repository with no history
set -euo pipefail
commit=1
if [[ "${1:-}" == --no-commit ]]; then
  commit=0
  shift
fi
fixture="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$1"
cp -R "$fixture"/. .
git init -q
if (( commit )); then
  git add -A
  git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "Initial commit"
fi
echo "scaffolded $1 in $(pwd)"
