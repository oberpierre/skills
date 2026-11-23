#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../build-carries-out-a-revert/scaffold.sh"
printf '\n# half-built change\n' >> notify/notifier.py
