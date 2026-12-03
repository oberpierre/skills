#!/usr/bin/env bash
set -euo pipefail
exec "$(dirname "$0")/../fixtures/ignored-plan.sh" out-of-order
