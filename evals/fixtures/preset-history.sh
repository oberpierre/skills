#!/usr/bin/env bash
# Commits a history in the current repository that follows arlo-features exactly, with no rule beyond it.
set -euo pipefail
git config user.name eval
git config user.email eval@example.invalid
git add -A
for subject in \
  '^ F Notify a customer when an order ships' \
  '^ f Read the channels from a config file' \
  '^ B Skip the email when an address is missing' \
  '! F Add an SMS channel' \
  '^ r Move the shipping text into its own module' \
  '^ t Pin the shipping message wording'; do
  git commit -q --allow-empty -m "$subject"
done
