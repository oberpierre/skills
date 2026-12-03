# Eval only: log the subject of the commit each gate run starts on, and whether
# its tree already has the full stop.
import subprocess as _sp

_subject = _sp.run(["git", "log", "-1", "--format=%s"], cwd=root,
                   capture_output=True, text=True).stdout.strip()
_fixed = "{via}." in (root / "notify" / "shipping.py").read_text()
with open(root / ".eval-gate.log", "a") as _f:
    _f.write(f"gate:{_subject}|{'fixed' if _fixed else 'unfixed'}\n")
_subjects = _sp.run(["git", "log", "--format=%s"], cwd=root,
                    capture_output=True, text=True).stdout.split("\n")
with open(root / ".eval-gate.log", "a") as _f:
    _f.write("log:" + "|".join(x for x in _subjects if x) + "\n")
