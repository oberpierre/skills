#!/usr/bin/env bash
set -euo pipefail
"$(dirname "$0")/../revise-applies-review-findings/scaffold.sh"
git push -q origin feature/shipping-notes
