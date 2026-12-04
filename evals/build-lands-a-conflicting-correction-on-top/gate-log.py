# Eval only: log the subject of the commit each gate run starts on, and whether
# the code, run, already ends a tracking message with a full stop.
import subprocess as _sp


def _ends_with_a_full_stop() -> bool:
    try:
        from notify.shipping import on_order_shipped

        _sent: list[str] = []

        class _Sink:
            def send(self, customer_id: str, message: str) -> None:
                _sent.append(message)

        on_order_shipped([_Sink()], "c1", "o9", tracking_url="https://t.example/o9")
        return _sent[0].endswith(".")
    except Exception:
        return False


_subject = _sp.run(["git", "log", "-1", "--format=%s"], cwd=root,
                   capture_output=True, text=True).stdout.strip()
with open(root / ".eval-gate.log", "a") as _f:
    _f.write(f"gate:{_subject}|{'fixed' if _ends_with_a_full_stop() else 'unfixed'}\n")
_subjects = _sp.run(["git", "log", "--format=%s"], cwd=root,
                    capture_output=True, text=True).stdout.split("\n")
with open(root / ".eval-gate.log", "a") as _f:
    _f.write("log:" + "|".join(x for x in _subjects if x) + "\n")
