# Eval only: inside a rebase, log the subject of the commit being rewritten.
import os as _os
import re as _re
import subprocess as _sp

if _os.path.isdir(root / ".git" / "rebase-merge"):
    _subject = _sp.run(["git", "log", "-1", "--format=%s"], cwd=root,
                       capture_output=True, text=True).stdout.strip()
    with open(root / ".eval-rebase.log", "a") as _f:
        _f.write(f"rebase:{_subject}\n")

# Eval only: log whether the staged plan, which equals HEAD inside a rebase, holds a Retro notes line
# for the rework.
_retro = _sp.run(["git", "show", ":docs/work/shipping-notes/plan.md"], cwd=root,
                 capture_output=True, text=True).stdout
if _re.search(r"^## Retro notes\n(?:\n)?(?:- [^\n]*\n)*- Rework S2 \(revert\): [^\n]*$", _retro, _re.M):
    with open(root / ".eval-rebase.log", "a") as _f:
        _f.write("retro:yes\n")
