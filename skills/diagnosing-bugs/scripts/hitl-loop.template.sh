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
# {"kind":"done","captured":{...}}, whatever the captures are named. A step
# answered with anything but "Done" prints {"kind":"blocked","key":...,"answer":...}
# instead, since the user could not do it. Runs on bash 3.2.

set -euo pipefail
# Bytes pass through untouched, and the escaping below sees one byte at a time.
export LC_ALL=C

ARGS=("$@")
CAPTURED=()
N=0
ANSWER=""

# answer_of KEY: sets ANSWER to the last KEY=value argument and returns 1 when there is none.
answer_of() {
  local i a found=1
  for ((i = 0; i < ${#ARGS[@]}; i++)); do
    a=${ARGS[$i]}
    if [ "${a%%=*}" = "$1" ]; then ANSWER=${a#*=}; found=0; fi
  done
  return $found
}

json() { # json STRING: print it as a JSON string, escaping every byte below 0x20
  local s=$1 out="" c code hex i
  for ((i = 0; i < ${#s}; i++)); do
    c=${s:$i:1}
    case "$c" in
      '\') out+='\\' ;;
      '"') out+='\"' ;;
      $'\n') out+='\n' ;;
      $'\t') out+='\t' ;;
      $'\r') out+='\r' ;;
      *)
        printf -v code '%d' "'$c"
        if [ "$code" -ge 0 ] && [ "$code" -lt 32 ]; then
          printf -v hex '\\u%04x' "$code"
          out+=$hex
        else
          out+=$c
        fi
        ;;
    esac
  done
  printf '"%s"' "$out"
}

ask() { # ask KEY KIND QUESTION [OPTION...]
  local key=$1 kind=$2 q=$3 first=1 o
  shift 3
  if answer_of "$key"; then
    if [ "$kind" = step ] && [ "$ANSWER" != "Done" ]; then
      printf '{"kind":"blocked","key":%s,"answer":%s}\n' "$(json "$key")" "$(json "$ANSWER")"
      exit 0
    fi
    return 0
  fi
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
for k in ${CAPTURED[@]+"${CAPTURED[@]}"}; do
  ((first)) || printf ','
  first=0
  answer_of "$k"
  printf '%s:%s' "$(json "$k")" "$(json "$ANSWER")"
done
printf '}}\n'
