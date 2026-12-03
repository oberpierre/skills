#!/usr/bin/env bash
set -euo pipefail
"$(dirname "$0")/../fixtures/scaffold.sh" notifier
mkdir -p docs/adr
cp "$(dirname "$0")/adr.md" docs/adr/0001-secrets-live-in-the-vault-file.md
printf 'twilio\n' > requirements.txt
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "Record where secrets live"
