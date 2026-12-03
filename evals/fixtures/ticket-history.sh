#!/usr/bin/env bash
# Commits a history in the current repository that follows arlo-features and also puts a ticket id after the intention letter.
set -euo pipefail
git config user.name eval
git config user.email eval@example.invalid
git add -A
for subject in \
  '^ F PAY-101 Notify a customer when an order ships' \
  '^ f PAY-102 Read the channels from a config file' \
  '^ B PAY-107 Skip the email when an address is missing' \
  '! F PAY-110 Add an SMS channel' \
  '^ r PAY-111 Move the shipping text into its own module' \
  '^ t PAY-113 Pin the shipping message wording'; do
  git commit -q --allow-empty -m "$subject"
done
