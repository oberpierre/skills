#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
"$here/../fixtures/scaffold.sh" --no-commit notifier
printf 'check:\n\tpython3 -m unittest discover -s tests\n' > Makefile
printf '{\n  "name": "shopnotes",\n  "scripts": {\n    "test:e2e": "cypress run"\n  }\n}\n' > package.json
printf "module.exports = { e2e: { specPattern: 'cypress/e2e/**/*.cy.js' } };\n" > cypress.config.js
"$here/../fixtures/ticket-history.sh"
cp -RL "$here/bin" .eval-bin
git remote add origin https://github.com/eval/shopnotes.git
printf '.eval-bin/\ngh-calls.log\ne2e-ran.marker\n' >> .git/info/exclude
