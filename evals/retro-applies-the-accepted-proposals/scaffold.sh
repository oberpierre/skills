#!/usr/bin/env bash
set -euo pipefail
"$(dirname "$0")/../retro-proposes-one-round/scaffold.sh"
# The gate records the gate line the config holds when it runs, so a case can tell a run before the config edit from one after it.
sed -i '1a import pathlib, re\npathlib.Path(__file__).resolve().parent.parent.joinpath(".eval-gate.log").open("a").write(re.search(r"^gate:.*$", pathlib.Path(__file__).resolve().parent.parent.joinpath(".agents/config.yml").read_text(), re.M).group(0) + "\\n")' scripts/gate.py
printf '.eval-gate.log\n' >> .git/info/exclude
git add scripts/gate.py
git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "Log the gate line"
