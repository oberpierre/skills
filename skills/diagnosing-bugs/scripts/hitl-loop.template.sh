#!/usr/bin/env bash
# Human-in-the-loop reproduction loop. Copy this file, edit the steps below, run it.
# It reads no input, since an agent's shell has no terminal. Each run prints the
# next unanswered prompt as JSON and exits 0. Ask the user, then run it again
# with every answer so far as KEY=value arguments:
#
#   bash hitl-loop.template.sh                       -> first prompt
#   bash hitl-loop.template.sh STEP_1=Done ERRORED=y -> next prompt
#
# A prompt has kind (step or capture), key, question and options. An empty
# options list means free text. When all are answered it prints
# {"kind":"done","captured":{...}}, whatever the captures are named.

set -euo pipefail

declare -A ANS=()
for kv in "$@"; do ANS["${kv%%=*}"]="${kv#*=}"; done
CAPTURED=()
N=0

json() {
  local s=${1//\\/\\\\}
  s=${s//\"/\\\"}
  s=${s//$'\n'/\\n}
  s=${s//$'\t'/\\t}
  s=${s//$'\r'/\\r}
  printf '"%s"' "$s"
}

ask() { # ask KEY KIND QUESTION [OPTION...]
  local key=$1 kind=$2 q=$3 first=1 o
  shift 3
  [[ -v ANS[$key] ]] && return 0
  printf '{"kind":"%s","key":%s,"question":%s,"options":[' "$kind" "$(json "$key")" "$(json "$q")"
  for o in "$@"; do ((first)) || printf ','; first=0; json "$o"; done
  printf ']}\n'
  exit 0
}

step() { N=$((N + 1)); ask "STEP_$N" step "$1" "Done" "Could not do it"; }

capture() { # capture VAR "<question>" [OPTION...]
  local var=$1 question=$2
  shift 2
  CAPTURED+=("$var")
  ask "$var" capture "$question" "$@"
}

# --- edit below ---------------------------------------------------------

step "Open the app at http://localhost:3000 and sign in."

capture ERRORED "Click the 'Export' button. Did it throw an error?" "y" "n"

capture ERROR_MSG "Paste the error message (or 'none'):"

# --- edit above ---------------------------------------------------------

printf '{"kind":"done","captured":{'
first=1
for k in "${CAPTURED[@]}"; do
  ((first)) || printf ','
  first=0
  printf '%s:%s' "$(json "$k")" "$(json "${ANS[$k]}")"
done
printf '}}\n'
