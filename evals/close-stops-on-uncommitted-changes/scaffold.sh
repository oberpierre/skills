#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../close-with-a-local-merge/scaffold.sh"
printf '\n# half-built change\n' >> notify/notifier.py
